import 'package:installed_apps/installed_apps.dart';
import 'package:installed_apps/app_info.dart';
class AppsService {
  List<AppInfo> _apps = [];
  Future<void> refresh() async {
    final all = await InstalledApps.getInstalledApps(withIcon: false);
    _apps = all.where((a) => a.isLaunchableApp).toList();
  }
  List<String> get appNames => _apps.map((a) => a.name).toList();
  static String _norm(String s) => s.toLowerCase().replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  AppInfo? find(String query) {
    final q = _norm(query);
    if (q.isEmpty) return null;
    for (final a in _apps) if (_norm(a.name) == q) return a;
    for (final a in _apps) { final n = _norm(a.name); if (n.contains(q) || (q.length > 3 && q.contains(n))) return a; }
    final qT = q.split(' ').where((t) => t.length > 2).toSet();
    AppInfo? best; int bs = 0;
    for (final a in _apps) { final s = qT.intersection(_norm(a.name).split(' ').toSet()).length; if (s > bs) { bs = s; best = a; } }
    return bs >= 1 ? best : null;
  }
  Future<bool> launch(String query) async {
    final app = find(query);
    if (app == null) return false;
    return await InstalledApps.startApp(app.packageName) ?? false;
  }
}
