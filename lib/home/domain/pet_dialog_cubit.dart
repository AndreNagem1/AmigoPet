import 'package:amigo_pet/pet_details/presentation/model/walking_info.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class PetDialogState {}

class PetDialogLoading extends PetDialogState {}

class PetDialogIdle extends PetDialogState {}

class PetDialogError extends PetDialogState {}

class PetDialogStartedWalk extends PetDialogState {}

class PetDialogFinishWalk extends PetDialogState {}

class PetDialogShowRegisterWalk extends PetDialogState {
  final WalkingInfo info;

  PetDialogShowRegisterWalk(this.info);
}

class PetDialogCubit extends Cubit<PetDialogState> {
  final String petName;

  PetDialogCubit(super.initialState, {required this.petName}) {
    loadWalkInfo();
  }

  final db = FirebaseFirestore.instance;

  void startWalk() async {
    emit(PetDialogLoading());
    try {
      CollectionReference collectionRef = db.collection("passeio");

      Map<String, dynamic> data = {
        'isWalking': true,
        'date': DateTime.now().toString()
      };

      await collectionRef.doc(petName).set(data);

      emit(PetDialogStartedWalk());
    } catch (e) {
      emit(PetDialogError());
    }
  }

  void stopWalk() async {
    emit(PetDialogLoading());
    try {
      CollectionReference collectionRef = db.collection("passeio");

      final walkingInfo = await loadWalkInfo();

      Map<String, dynamic> data = {
        'isWalking': false,
        'date': DateTime.now().toString(),
      };

      await collectionRef.doc(petName).set(data);

      if (walkingInfo != null) {
        emit(PetDialogShowRegisterWalk(walkingInfo));
      } else {
        emit(PetDialogError());
      }
    } catch (e) {
      emit(PetDialogError());
    }
  }

  Future<WalkingInfo?> loadWalkInfo() async {
    emit(PetDialogLoading());

    try {
      WalkingInfo? walkingInfo;

      var docSnapshot = await db.collection('passeio').doc(petName).get();

      if (!docSnapshot.exists) {
        emit(PetDialogIdle());
        print("No data found for pet: $petName");
        return null;
      }

      var data = docSnapshot.data();
      if (data == null) {
        emit(PetDialogIdle());
        return null;
      }

      walkingInfo = WalkingInfo(
        isWalking: data['isWalking'],
        date: DateTime.parse(data['date']),
      );

      if (walkingInfo.isWalking) {
        emit(PetDialogStartedWalk());
      } else {
        emit(PetDialogIdle());
      }
      return walkingInfo;
    } catch (error) {
      emit(PetDialogError());
      print('Failed to load walking for $petName: $error');
    }
    return null;
  }

  void resetState() async {
    emit(PetDialogIdle());
  }
}
