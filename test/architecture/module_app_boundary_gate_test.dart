import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

final RegExp _importPattern = RegExp(
  r'''^\s*import\b''',
);

final RegExp _quotedUriPattern = RegExp('''['"]([^'"]+)['"]''');

/// Varre [modulesRoot] e devolve violações de fronteira INV-07.
///
/// Viola quando um arquivo em lib/modules importa:
/// - `package:service_track/app/...` (ou o pacote app raiz)
/// - um import relativo que resolve para dentro de `lib/app/`.
({List<String> violations, int filesScanned}) scanModuleAppImports(
  Directory modulesRoot,
) {
  final violations = <String>[];
  var filesScanned = 0;

  if (!modulesRoot.existsSync()) {
    return (violations: violations, filesScanned: filesScanned);
  }

  final files = modulesRoot
      .listSync(recursive: true, followLinks: false)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'));

  for (final file in files) {
    filesScanned++;
    final lines = file.readAsLinesSync();
    var inBlockComment = false;
    String? pendingImport;
    var pendingImportStartLine = 0;

    for (var i = 0; i < lines.length; i++) {
      final stripped = _stripLineComments(lines[i], inBlockComment: inBlockComment);
      inBlockComment = stripped.inBlockComment;
      final codeOnly = stripped.code;

      String? directive;
      int? directiveLine;
      if (pendingImport != null) {
        pendingImport = '$pendingImport ${codeOnly.trim()}';
        if (pendingImport.contains(';')) {
          directive = pendingImport;
          directiveLine = pendingImportStartLine;
          pendingImport = null;
        }
      } else {
        final trimmed = codeOnly.trimLeft();
        if (RegExp(r'^import\b').hasMatch(trimmed)) {
          if (trimmed.contains(';')) {
            directive = codeOnly;
            directiveLine = i + 1;
          } else {
            pendingImport = codeOnly.trimRight();
            pendingImportStartLine = i + 1;
          }
        }
      }

      if (directive == null || directiveLine == null) continue;
      if (!_importPattern.hasMatch(directive.trimLeft())) continue;
      final normalizedPath = file.path.replaceAll('\\', '/');

      for (final match in _quotedUriPattern.allMatches(directive)) {
        final uri = match.group(1)!;
        if (_isAppPackageImport(uri) || _isRelativeImportToApp(uri, file)) {
          violations.add('$normalizedPath:$directiveLine: $uri');
        }
      }
    }
  }

  return (violations: violations, filesScanned: filesScanned);
}

class _StripResult {
  final String code;
  final bool inBlockComment;

  const _StripResult(this.code, this.inBlockComment);
}

_StripResult _stripLineComments(String line, {required bool inBlockComment}) {
  final buffer = StringBuffer();
  var i = 0;
  var inBlock = inBlockComment;

  while (i < line.length) {
    if (inBlock) {
      final end = line.indexOf('*/', i);
      if (end == -1) {
        return _StripResult(buffer.toString(), true);
      }
      i = end + 2;
      inBlock = false;
      continue;
    }

    if (i + 1 < line.length && line[i] == '/' && line[i + 1] == '*') {
      inBlock = true;
      i += 2;
      continue;
    }

    if (i + 1 < line.length && line[i] == '/' && line[i + 1] == '/') {
      break;
    }

    buffer.write(line[i]);
    i++;
  }

  return _StripResult(buffer.toString(), inBlock);
}

bool _isAppPackageImport(String uri) {
  return uri == 'package:service_track/app.dart' ||
      uri.startsWith('package:service_track/app/');
}

bool _isRelativeImportToApp(String uri, File sourceFile) {
  if (uri.startsWith('dart:') || uri.startsWith('package:')) return false;
  final sourceDir = p.dirname(sourceFile.path);
  final resolved = p.normalize(p.join(sourceDir, uri));
  final normalized = resolved.replaceAll('\\', '/');
  return normalized == 'lib/app' ||
      normalized.startsWith('lib/app/') ||
      normalized.contains('/lib/app/') ||
      normalized.endsWith('/lib/app');
}

void main() {
  test('INV-07: nenhum import de lib/app dentro de lib/modules/', () {
    final modulesDir = Directory('lib/modules');
    expect(modulesDir.existsSync(), isTrue);

    final result = scanModuleAppImports(modulesDir);
    expect(
      result.filesScanned,
      greaterThan(0),
      reason: 'O gate deve varrer arquivos; zero arquivos é vacuidade.',
    );
    expect(
      result.violations,
      isEmpty,
      reason:
          'Módulos não podem importar lib/app (INV-07). '
          'Mova o contrato para core ou injete por porta:\n'
          '${result.violations.join('\n')}',
    );
  });

  test(
    'INV-07: prova negativa — import package de app reprova o gate',
    () {
      final fixture = Directory.systemTemp.createTempSync('gate-inv07-pkg-');
      try {
        final moduleDir = Directory(p.join(fixture.path, 'lib', 'modules', 'feature'))
          ..createSync(recursive: true);
        File(p.join(moduleDir.path, 'bad.dart')).writeAsStringSync(
          "import 'package:service_track/app/app_services.dart';\n",
        );

        final result = scanModuleAppImports(
          Directory(p.join(fixture.path, 'lib', 'modules')),
        );

        expect(result.filesScanned, 1);
        expect(result.violations, hasLength(1));
        expect(result.violations.single, contains('bad.dart:1:'));
        expect(
          result.violations.single,
          contains('package:service_track/app/app_services.dart'),
        );
      } finally {
        fixture.deleteSync(recursive: true);
      }
    },
  );

  test(
    'INV-07: prova negativa — import relativo para lib/app reprova o gate',
    () {
      final fixture = Directory.systemTemp.createTempSync('gate-inv07-rel-');
      try {
        final moduleDir = Directory(p.join(fixture.path, 'lib', 'modules', 'feature'))
          ..createSync(recursive: true);
        Directory(p.join(fixture.path, 'lib', 'app', 'theme'))
            .createSync(recursive: true);
        File(p.join(moduleDir.path, 'bad.dart')).writeAsStringSync(
          "import '../../app/theme/app_colors.dart';\n",
        );

        final result = scanModuleAppImports(
          Directory(p.join(fixture.path, 'lib', 'modules')),
        );

        expect(result.filesScanned, 1);
        expect(result.violations, hasLength(1));
        expect(result.violations.single, contains('bad.dart:1:'));
        expect(result.violations.single, contains('../../app/theme/app_colors.dart'));
      } finally {
        fixture.deleteSync(recursive: true);
      }
    },
  );

  test('INV-07: import de core é permitido', () {
    final fixture = Directory.systemTemp.createTempSync('gate-inv07-ok-');
    try {
      final moduleDir = Directory(p.join(fixture.path, 'lib', 'modules', 'feature'))
        ..createSync(recursive: true);
      File(p.join(moduleDir.path, 'ok.dart')).writeAsStringSync(
        "import 'package:service_track/core/ui/.index.dart';\n",
      );

      final result = scanModuleAppImports(
        Directory(p.join(fixture.path, 'lib', 'modules')),
      );

      expect(result.filesScanned, 1);
      expect(result.violations, isEmpty);
    } finally {
      fixture.deleteSync(recursive: true);
    }
  });

  test(
    'INV-07: prova negativa — root relativo (cwd) detecta import relativo para app',
    () {
      final fixture = Directory.systemTemp.createTempSync('gate-inv07-cwd-');
      final originalCwd = Directory.current;
      try {
        final moduleDir = Directory(p.join(fixture.path, 'lib', 'modules', 'feature'))
          ..createSync(recursive: true);
        Directory(p.join(fixture.path, 'lib', 'app', 'theme'))
            .createSync(recursive: true);
        File(p.join(moduleDir.path, 'bad.dart')).writeAsStringSync(
          "import '../../app/theme/app_colors.dart';\n",
        );

        Directory.current = fixture.path;
        final result = scanModuleAppImports(Directory('lib/modules'));

        expect(result.filesScanned, 1);
        expect(result.violations, hasLength(1));
        expect(result.violations.single, contains('bad.dart:1:'));
        expect(result.violations.single, contains('../../app/theme/app_colors.dart'));
      } finally {
        Directory.current = originalCwd;
        fixture.deleteSync(recursive: true);
      }
    },
  );

  test(
    'INV-07: prova negativa — import multiline para app reprova o gate',
    () {
      final fixture = Directory.systemTemp.createTempSync('gate-inv07-ml-');
      try {
        final moduleDir = Directory(p.join(fixture.path, 'lib', 'modules', 'feature'))
          ..createSync(recursive: true);
        File(p.join(moduleDir.path, 'bad.dart')).writeAsStringSync(
          "import\n    'package:service_track/app/app_services.dart';\n",
        );

        final result = scanModuleAppImports(
          Directory(p.join(fixture.path, 'lib', 'modules')),
        );

        expect(result.filesScanned, 1);
        expect(result.violations, hasLength(1));
        expect(result.violations.single, contains('bad.dart:1:'));
        expect(
          result.violations.single,
          contains('package:service_track/app/app_services.dart'),
        );
      } finally {
        fixture.deleteSync(recursive: true);
      }
    },
  );

  test(
    'INV-07: import de app dentro de bloco de comentário não é violação',
    () {
      final fixture = Directory.systemTemp.createTempSync('gate-inv07-comment-');
      try {
        final moduleDir = Directory(p.join(fixture.path, 'lib', 'modules', 'feature'))
          ..createSync(recursive: true);
        File(p.join(moduleDir.path, 'commented.dart')).writeAsStringSync(
          "/*\nimport 'package:service_track/app/app_services.dart';\n*/\nconst x = 1;\n",
        );
        File(p.join(moduleDir.path, 'inline.dart')).writeAsStringSync(
          "/* import 'package:service_track/app/app_services.dart'; */\nconst x = 1;\n",
        );

        final result = scanModuleAppImports(
          Directory(p.join(fixture.path, 'lib', 'modules')),
        );

        expect(result.filesScanned, 2);
        expect(result.violations, isEmpty);
      } finally {
        fixture.deleteSync(recursive: true);
      }
    },
  );

  test(
    'INV-07: prova negativa — import condicional com URI proibida reprova o gate',
    () {
      final fixture = Directory.systemTemp.createTempSync('gate-inv07-cond-');
      try {
        final moduleDir =
            Directory(p.join(fixture.path, 'lib', 'modules', 'feature'))
              ..createSync(recursive: true);
        File(p.join(moduleDir.path, 'conditional.dart')).writeAsStringSync(
          "import 'package:service_track/core/ui/.index.dart' "
          "if (dart.library.io) 'package:service_track/app/app_services.dart';\n",
        );

        final result = scanModuleAppImports(
          Directory(p.join(fixture.path, 'lib', 'modules')),
        );

        expect(result.filesScanned, 1);
        expect(result.violations, hasLength(1));
        expect(result.violations.single, contains('conditional.dart:1:'));
        expect(
          result.violations.single,
          contains('package:service_track/app/app_services.dart'),
        );
      } finally {
        fixture.deleteSync(recursive: true);
      }
    },
  );

  test(
    'INV-07: prova negativa — import condicional com URI relativa proibida reprova o gate',
    () {
      final fixture = Directory.systemTemp.createTempSync('gate-inv07-condrel-');
      try {
        final moduleDir =
            Directory(p.join(fixture.path, 'lib', 'modules', 'feature'))
              ..createSync(recursive: true);
        Directory(p.join(fixture.path, 'lib', 'app', 'theme'))
            .createSync(recursive: true);
        File(p.join(moduleDir.path, 'conditional_rel.dart')).writeAsStringSync(
          "import 'package:service_track/core/ui/.index.dart' "
          "if (dart.library.io) '../../app/theme/app_colors.dart';\n",
        );

        final result = scanModuleAppImports(
          Directory(p.join(fixture.path, 'lib', 'modules')),
        );

        expect(result.filesScanned, 1);
        expect(result.violations, hasLength(1));
        expect(result.violations.single, contains('conditional_rel.dart:1:'));
        expect(
          result.violations.single,
          contains('../../app/theme/app_colors.dart'),
        );
      } finally {
        fixture.deleteSync(recursive: true);
      }
    },
  );
}
