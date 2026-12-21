import "package:analysis_server_plugin/plugin.dart";
import "package:analysis_server_plugin/registry.dart";
import "package:fbh_lint/src/rules/prefer_guard_clauses.dart";
import "package:fbh_lint/src/rules/sort_statics_and_constructors_first.dart";

/// The plugin instance that the Dart analysis server loads.
final plugin = FbhLintPlugin();

/// Analyzer plugin with custom lint rules for Flutter Bounty Hunters projects.
class FbhLintPlugin extends Plugin {
  @override
  String get name => "fbh_lint";

  @override
  void register(PluginRegistry registry) {
    registry
      ..registerLintRule(PreferGuardClauses())
      ..registerLintRule(SortStaticsAndConstructorsFirst());
  }
}
