import 'package:flutter/foundation.dart';

import '../../core/app_exception.dart';
import '../../core/command.dart';
import '../../core/result.dart';
import '../../data/models/business_application.dart';
import '../../data/repositories/business_application_repository.dart';
import '../../domain/business_application_rules.dart';

class BusinessApplicationViewModel extends ChangeNotifier {
  BusinessApplicationViewModel(this._repo) {
    submit = Command1<void, NewBusinessApplication>(_submit);
  }

  final BusinessApplicationRepository _repo;
  late final Command1<void, NewBusinessApplication> submit;

  Future<Result<void>> _submit(NewBusinessApplication application) {
    final error = BusinessApplicationRules.validate(
      ownerName: application.ownerName,
      contactNumber: application.contactNumber,
      placeName: application.placeName,
      address: application.address,
      type: application.type,
      publicPage: application.publicPage,
      agreedToTerms: application.agreedToTerms,
    );
    if (error != null) return Future.value(Failure<void>(AppException(error)));
    return _repo.submit(application);
  }

  @override
  void dispose() {
    submit.dispose();
    super.dispose();
  }
}
