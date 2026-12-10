import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:business/models/follower_model.dart';
import 'package:business/services/api_calls.dart';

class FollowerProvider {
  final FirebaseFirestore firebaseFirestore;
  FollowerProvider({required this.firebaseFirestore});

  Future<void> updateDataFirestore(String collectionPath, String path, Map<String, String> dataNeedUpdate) {
    return firebaseFirestore.collection(collectionPath).doc(path).update(dataNeedUpdate);
  }

  StreamController<List<follower_model>> getStreamEndpoiont(String merchant_uid, int limit, String? textSearch,String authorizationi) {
    StreamController<List<follower_model>>? myFollowers;
    call_api call_center=new call_api();
    if(textSearch?.isNotEmpty == true){
      call_center.getFollowersTxt(textSearch!,authorizationi).then((value) {
        if(value['message']=="Follower Retrieved"){
          myFollowers!.add(value['data'].map((e) =>follower_model.fromJson(e)).toList());
        }
      });
    }else{
       call_center.getFollowers(merchant_uid,authorizationi).then((value) {
         if(value['message']=="Follower Retrieved"){
           myFollowers!.add(value['data'].map((e) =>follower_model.fromJson(e)).toList());
         }

       });
    }
    return myFollowers!;

  }
}