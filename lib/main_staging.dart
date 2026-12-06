import 'package:job_tracker/bootstrap.dart';
import 'package:job_tracker/core/config/flavor_config.dart';

Future<void> main() => bootstrap(FlavorConfig.fromEnvironment(Flavor.staging));
