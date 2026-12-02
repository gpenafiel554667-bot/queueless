import 'package:flutter/foundation.dart';

import '../../core/app_exception.dart';
import '../../core/command.dart';
import '../../core/result.dart';
import '../../data/models/app_user.dart';
import '../../data/repositories/account_repository.dart';
import '../../data/repositories/photo_repository.dart';
import '../../domain/profile_rules.dart';

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel(this._account, this._photos) {
    saveNickname = Command1<void, (String, AppUser)>(_saveNickname);
    changePhoto = Command1<bool, AppUser>(_changePhoto);
    removePhoto = Command1<void, AppUser>(_removePhoto);
  }

  final AccountRepository _account;
  final PhotoRepository _photos;

  late final Command1<void, (String, AppUser)> saveNickname;
  late final Command1<bool, AppUser> changePhoto;
  late final Command1<void, AppUser> removePhoto;

  Future<Result<void>> _saveNickname((String, AppUser) input) {
    final nickname = input.$1.trim();
    final error = ProfileRules.validateNickname(nickname);
    if (error != null) {
      return Future.value(Failure<void>(AppException(error)));
    }
    return _account.updateProfile(nickname, input.$2.profilePhotoUrl);
  }

  Future<Result<bool>> _changePhoto(AppUser user) async {
    final uploaded = await _photos.pickAndUpload();
    if (uploaded is Failure<String?>) return Failure<bool>(uploaded.error);
    final url = (uploaded as Ok<String?>).value;
    if (url == null) return const Ok<bool>(false);

    final saved = await _account.updateProfile(user.displayName, url);
    if (saved is Failure<void>) return Failure<bool>(saved.error);
    return const Ok<bool>(true);
  }

  Future<Result<void>> _removePhoto(AppUser user) =>
      _account.updateProfile(user.displayName, null);

  @override
  void dispose() {
    saveNickname.dispose();
    changePhoto.dispose();
    removePhoto.dispose();
    super.dispose();
  }
}
