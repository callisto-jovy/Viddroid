import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:viddroid/scripting/limited_request.dart';
import 'package:viddroid/scripting/script_worker.dart' show ScriptException;
import 'package:viddroid/util/extensions/string_extension.dart';

/// Reads the scripts of a public git repository.
///
/// Speaks just enough of git's HTTP protocol to download the newest commit of
/// the default branch, as there is no git on a TV or in the macOS sandbox.
class GitRepository {
  final String url;

  GitRepository._(this.url);

  /// Throws a [ScriptException] if [url] cannot be used.
  factory GitRepository(String url) {
    final Uri? uri = Uri.tryParse(url.trim());
    // Without encryption, anyone in between could replace the scripts.
    if (uri == null || !uri.isScheme('https') || uri.host.isEmpty) {
      throw const ScriptException(
          'The address of the repository must start with https://');
    }
    if (uri.userInfo.isNotEmpty || uri.hasQuery || uri.hasFragment) {
      throw const ScriptException(
          'Only the plain address of a public repository is supported');
    }
    return GitRepository._(uri.toString().replaceFirst(RegExp(r'/+$'), ''));
  }

  /// Unique and safe as a file name on every platform.
  String get folderName {
    final String name = url
        .split('/')
        .last
        .replaceFirst(RegExp(r'\.git$'), '')
        .replaceAll(RegExp('[^A-Za-z0-9_-]'), '_');
    return '$name-${url.toMD5.substring(0, 8)}';
  }

  static const String _service = 'git-upload-pack';

  /// The newest commit, and the address which the server redirected to.
  Future<(String commit, String url)> _head() async {
    final Response<List<int>> response = await _request(
        'GET', '$url/info/refs?service=$_service',
        accept: 'application/x-$_service-advertisement');
    final String base =
        response.realUri.toString().split('/info/refs?service=').first;
    if (!base.startsWith('https://')) {
      throw const ScriptException('The server redirects to an unsafe address');
    }
    // <length>HEAD's commit<space>HEAD<null>capabilities
    final String body = latin1.decode(response.data!);
    final String? commit =
        RegExp('[0-9a-f]{4}([0-9a-f]{40}) HEAD\x00').firstMatch(body)?[1];
    if (commit == null) {
      throw ScriptException('There is no usable git repository at $url');
    }
    return (commit, base);
  }

  Future<String> head() async => (await _head()).$1;

  /// The newest commit and its scripts, as file names with their content.
  Future<(String commit, Map<String, String> scripts)> download() async {
    final (String commit, String base) = await _head();
    final Response<List<int>> response =
        await _request('POST', '$base/$_service',
            accept: 'application/x-$_service-result',
            body: '${_line('want $commit no-progress\n')}${_line('deepen 1\n')}'
                '0000${_line('done\n')}');
    return (
      commit,
      await compute(_readScripts, (Uint8List.fromList(response.data!), commit))
    );
  }

  static String _line(String text) =>
      (text.length + 4).toRadixString(16).padLeft(4, '0') + text;

  Future<Response<List<int>>> _request(String method, String url,
      {required String accept, String? body}) async {
    try {
      return await limitedRequest<List<int>>(method, url,
          body: body,
          headers: {
            // Some servers only speak the protocol with git itself.
            'user-agent': 'git/2.0 (viddroid)',
            'accept': accept,
            if (body != null) 'content-type': 'application/x-$_service-request',
          },
          responseType: ResponseType.bytes);
    } on DioException catch (e) {
      final int? status = e.response?.statusCode;
      throw ScriptException(status == null
          ? 'Could not reach ${this.url}: ${e.message ?? e.error}'
          : 'There is no public git repository at ${this.url} '
              '(status $status)');
    }
  }
}

/// More than enough for scripts, and little enough for the memory of a TV.
const int _maxUnpackedBytes = 64 * 1024 * 1024;

/// Names which are safe on every platform, others are ignored.
final RegExp _scriptName = RegExp(r'^[A-Za-z0-9_][A-Za-z0-9_. -]*\.dart$');

typedef _Object = ({int type, Uint8List data});

const int _commitType = 1, _treeType = 2, _blobType = 3;
const Map<int, String> _typeNames = {
  1: 'commit',
  2: 'tree',
  3: 'blob',
  4: 'tag'
};

Map<String, String> _readScripts((Uint8List response, String commit) input) {
  final Map<String, _Object> objects = _readPack(input.$1);
  Uint8List read(String? id, int type) {
    final _Object? object = objects[id];
    if (object == null || object.type != type) {
      throw const ScriptException('The repository is incomplete');
    }
    return object.data;
  }

  final String commit = latin1.decode(read(input.$2, _commitType));
  Map<String, ({bool isFolder, bool isFile, String id})> files =
      _readTree(read(commit.substring(5, 45), _treeType));
  final folder = files['scripts'];
  if (folder != null && folder.isFolder) {
    files = _readTree(read(folder.id, _treeType));
  }
  return {
    for (final file in files.entries)
      if (file.value.isFile && _scriptName.hasMatch(file.key))
        file.key:
            utf8.decode(read(file.value.id, _blobType), allowMalformed: true)
  };
}

/// Entries are `<mode> <name>\0<20 bytes id>`. Links are neither a folder nor
/// a file, so they are never followed.
Map<String, ({bool isFolder, bool isFile, String id})> _readTree(
    Uint8List tree) {
  final Map<String, ({bool isFolder, bool isFile, String id})> entries = {};
  int position = 0;
  while (position < tree.length) {
    final int space = tree.indexOf(0x20, position);
    final int end = tree.indexOf(0, space);
    final String mode = latin1.decode(tree.sublist(position, space));
    entries[utf8.decode(tree.sublist(space + 1, end), allowMalformed: true)] = (
      isFolder: mode == '40000',
      isFile: mode.startsWith('100'),
      id: _hex(tree, end + 1)
    );
    position = end + 21;
  }
  return entries;
}

String _hex(Uint8List bytes, int position) => [
      for (int i = position; i < position + 20; i++)
        bytes[i].toRadixString(16).padLeft(2, '0')
    ].join();

/// Returns all objects of the answer by their id.
Map<String, _Object> _readPack(Uint8List bytes) {
  int position = 0;
  // Lines, each with its length as four hex digits, come before the pack.
  while (true) {
    final int length = int.parse(
        latin1.decode(bytes.sublist(position, position + 4)),
        radix: 16);
    final String line = length == 0
        ? ''
        : latin1.decode(bytes.sublist(position + 4, position + length));
    position += length == 0 ? 4 : length;
    if (line.startsWith('ERR ')) throw ScriptException(line.substring(4));
    if (line.startsWith('NAK')) break;
  }

  final Uint8List pack = Uint8List.sublistView(bytes, position);
  final int end = pack.length - 20;
  if (latin1.decode(pack.sublist(0, 4)) != 'PACK' ||
      sha1.convert(Uint8List.sublistView(pack, 0, end)).toString() !=
          _hex(pack, end)) {
    throw const ScriptException('The download is damaged');
  }
  final int count = ByteData.sublistView(pack).getUint32(8);

  final Map<String, _Object> objects = {};
  final List<(String base, Uint8List delta)> deltas = [];
  int unpacked = 0;
  void checkSize(int added) {
    if ((unpacked += added) > _maxUnpackedBytes) {
      throw const ScriptException('The repository is too large');
    }
  }

  void add(int type, Uint8List data) {
    final String header = '${_typeNames[type]} ${data.length}\x00';
    final String id =
        sha1.convert([...latin1.encode(header), ...data]).toString();
    objects[id] = (type: type, data: data);
  }

  position = 12;
  for (int i = 0; i < count; i++) {
    int byte = pack[position++];
    final int type = (byte >> 4) & 7;
    int size = byte & 15;
    for (int shift = 4; byte >= 0x80; shift += 7) {
      byte = pack[position++];
      size |= (byte & 0x7f) << shift;
    }
    String? base;
    if (type == 7) {
      base = _hex(pack, position);
      position += 20;
    } else if (!_typeNames.containsKey(type)) {
      throw const ScriptException('The repository has an unknown format');
    }
    checkSize(size);
    final Uint8List data;
    (data, position) = _inflate(pack, position, size);
    base == null ? add(type, data) : deltas.add((base, data));
  }

  // The base of a delta can be a delta itself, and come after it.
  while (deltas.isNotEmpty) {
    final int before = deltas.length;
    deltas.removeWhere((delta) {
      final _Object? base = objects[delta.$1];
      if (base == null) return false;
      final Uint8List data = _applyDelta(base.data, delta.$2);
      checkSize(data.length);
      add(base.type, data);
      return true;
    });
    if (deltas.length == before) {
      throw const ScriptException('The repository is incomplete');
    }
  }
  return objects;
}

/// Unpacks the zlib data at [position] and returns the position after it.
(Uint8List, int) _inflate(Uint8List pack, int position, int size) {
  // dart:io cannot tell where the data ends, in contrast to this.
  final InputMemoryStream input =
      InputMemoryStream(Uint8List.sublistView(pack, position + 2));
  final OutputMemoryStream output = OutputMemoryStream(size: size);
  final Inflate inflate = Inflate.lazy(input, output: output);
  while (inflate.inflateBlock()) {
    if (output.length > size) break;
  }
  final Uint8List data = Uint8List.fromList(output.getBytes());

  // The last bytes may have been read ahead, the checksum tells the position.
  final int checksum = getAdler32(data);
  final ByteData view = ByteData.sublistView(pack);
  final int read = position + 2 + input.position;
  for (int end = read; end >= read - 4; end--) {
    if (data.length == size &&
        end + 4 <= pack.length &&
        view.getUint32(end) == checksum) {
      return (data, end + 4);
    }
  }
  throw const ScriptException('The download is damaged');
}

/// A delta is a list of ranges to copy from [base] and of new bytes.
Uint8List _applyDelta(Uint8List base, Uint8List delta) {
  int position = 0;
  int readSize() {
    int size = 0;
    for (int shift = 0;; shift += 7) {
      final int byte = delta[position++];
      size |= (byte & 0x7f) << shift;
      if (byte < 0x80) return size;
    }
  }

  readSize(); // of the base
  final int size = readSize();
  final BytesBuilder result = BytesBuilder(copy: false);
  while (position < delta.length && result.length <= size) {
    final int command = delta[position++];
    if (command < 0x80) {
      result.add(Uint8List.sublistView(delta, position, position + command));
      position += command;
      continue;
    }
    int offset = 0;
    int length = 0;
    for (int i = 0; i < 4; i++) {
      if (command & (1 << i) != 0) offset |= delta[position++] << (8 * i);
    }
    for (int i = 0; i < 3; i++) {
      if (command & (0x10 << i) != 0) length |= delta[position++] << (8 * i);
    }
    if (length == 0) length = 0x10000;
    result.add(Uint8List.sublistView(base, offset, offset + length));
  }
  if (result.length != size) {
    throw const ScriptException('The download is damaged');
  }
  return result.takeBytes();
}
