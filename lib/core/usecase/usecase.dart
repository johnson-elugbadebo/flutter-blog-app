import 'package:blog_app/core/error/failures.dart';
import 'package:fpdart/fpdart.dart';

// Interface for UseCase
abstract interface class UseCase<SuccessType, Params> {
  Future<Either<Failure, SuccessType>> call(Params params);
}
