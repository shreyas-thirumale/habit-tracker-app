import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FriendsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Search for users by name
  Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    if (query.isEmpty) return [];

    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return [];

      final querySnapshot = await _firestore
          .collection('users')
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThan: query + '\uf8ff')
          .limit(10)
          .get();

      List<Map<String, dynamic>> users = [];
      for (var doc in querySnapshot.docs) {
        if (doc.id != currentUser.uid) {
          final data = doc.data();
          final name = data['name'] ?? data['email']?.split('@')[0] ?? 'User';
          users.add({
            'uid': doc.id,
            'username': name,
            'email': data['email'] ?? '',
            'displayName': data['name'] ?? name,
          });
        }
      }
      return users;
    } catch (e) {
      print('Error searching users: $e');
      return [];
    }
  }

  // Send friend request
  Future<bool> sendFriendRequest(String targetUserId) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return false;

      // Check if request already exists
      final existingRequest = await _firestore
          .collection('friendRequests')
          .where('fromUserId', isEqualTo: currentUser.uid)
          .where('toUserId', isEqualTo: targetUserId)
          .where('status', isEqualTo: 'pending')
          .get();

      if (existingRequest.docs.isNotEmpty) {
        return false; // Request already sent
      }

      await _firestore.collection('friendRequests').add({
        'fromUserId': currentUser.uid,
        'toUserId': targetUserId,
        'status': 'pending',
        'timestamp': FieldValue.serverTimestamp(),
      });

      return true;
    } catch (e) {
      print('Error sending friend request: $e');
      return false;
    }
  }

  // Get incoming friend requests
  Stream<List<Map<String, dynamic>>> getIncomingRequests() {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return Stream.value([]);

    return _firestore
        .collection('friendRequests')
        .where('toUserId', isEqualTo: currentUser.uid)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .asyncMap((snapshot) async {
          List<Map<String, dynamic>> requests = [];
          for (var doc in snapshot.docs) {
            final data = doc.data();
            final fromUserDoc = await _firestore
                .collection('users')
                .doc(data['fromUserId'])
                .get();

            if (fromUserDoc.exists) {
              final userData = fromUserDoc.data()!;
              final name =
                  userData['name'] ??
                  userData['email']?.split('@')[0] ??
                  'User';
              requests.add({
                'requestId': doc.id,
                'fromUserId': data['fromUserId'],
                'username': name,
                'displayName': userData['name'] ?? name,
                'timestamp': data['timestamp'],
              });
            }
          }
          return requests;
        });
  }

  // Accept friend request
  Future<bool> acceptFriendRequest(String requestId) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return false;

      final requestDoc = await _firestore
          .collection('friendRequests')
          .doc(requestId)
          .get();

      if (!requestDoc.exists) return false;

      final requestData = requestDoc.data()!;
      final fromUserId = requestData['fromUserId'];
      final toUserId = requestData['toUserId'];

      // Update request status
      await _firestore.collection('friendRequests').doc(requestId).update({
        'status': 'accepted',
      });

      // Add to friends collection - only create one document per friendship
      await _firestore
          .collection('friends')
          .doc('${fromUserId}_${toUserId}')
          .set({
            'user1Id': fromUserId,
            'user2Id': toUserId,
            'timestamp': FieldValue.serverTimestamp(),
            'acceptedAt': FieldValue.serverTimestamp(),
          });

      return true;
    } catch (e) {
      print('Error accepting friend request: $e');
      return false;
    }
  }

  // Deny friend request
  Future<bool> denyFriendRequest(String requestId) async {
    try {
      await _firestore.collection('friendRequests').doc(requestId).update({
        'status': 'denied',
      });

      return true;
    } catch (e) {
      print('Error denying friend request: $e');
      return false;
    }
  }

  // Get friends list
  Stream<List<Map<String, dynamic>>> getFriends() {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return Stream.value([]);

    return _firestore
        .collection('friends')
        .where('user1Id', isEqualTo: currentUser.uid)
        .snapshots()
        .asyncMap((snapshot) async {
          List<Map<String, dynamic>> friends = [];

          // Get friends where current user is user1
          for (var doc in snapshot.docs) {
            final data = doc.data();
            final friendDoc = await _firestore
                .collection('users')
                .doc(data['user2Id'])
                .get();

            if (friendDoc.exists) {
              final friendData = friendDoc.data()!;
              final name =
                  friendData['name'] ??
                  friendData['email']?.split('@')[0] ??
                  'User';
              friends.add({
                'uid': data['user2Id'],
                'username': name,
                'displayName': friendData['name'] ?? name,
                'email': friendData['email'] ?? '',
              });
            }
          }

          // Get friends where current user is user2
          final snapshot2 = await _firestore
              .collection('friends')
              .where('user2Id', isEqualTo: currentUser.uid)
              .get();

          for (var doc in snapshot2.docs) {
            final data = doc.data();
            final friendDoc = await _firestore
                .collection('users')
                .doc(data['user1Id'])
                .get();

            if (friendDoc.exists) {
              final friendData = friendDoc.data()!;
              final name =
                  friendData['name'] ??
                  friendData['email']?.split('@')[0] ??
                  'User';
              friends.add({
                'uid': data['user1Id'],
                'username': name,
                'displayName': friendData['name'] ?? name,
                'email': friendData['email'] ?? '',
              });
            }
          }

          // Remove duplicates based on uid
          final uniqueFriends = <String, Map<String, dynamic>>{};
          for (var friend in friends) {
            uniqueFriends[friend['uid']] = friend;
          }

          return uniqueFriends.values.toList();
        });
  }

  // Remove friend
  Future<bool> removeFriend(String friendUserId) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return false;

      // Try to delete both possible document IDs to handle any existing duplicates
      await _firestore
          .collection('friends')
          .doc('${currentUser.uid}_$friendUserId')
          .delete();

      await _firestore
          .collection('friends')
          .doc('${friendUserId}_${currentUser.uid}')
          .delete();

      return true;
    } catch (e) {
      print('Error removing friend: $e');
      return false;
    }
  }

  // Check if users are friends
  Future<bool> areFriends(String otherUserId) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return false;

      // Check both possible document IDs to handle any existing duplicates
      final doc1 = await _firestore
          .collection('friends')
          .doc('${currentUser.uid}_$otherUserId')
          .get();

      final doc2 = await _firestore
          .collection('friends')
          .doc('${otherUserId}_${currentUser.uid}')
          .get();

      return doc1.exists || doc2.exists;
    } catch (e) {
      print('Error checking friendship status: $e');
      return false;
    }
  }

  // Check if friend request is pending
  Future<bool> isRequestPending(String otherUserId) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return false;

      final snapshot = await _firestore
          .collection('friendRequests')
          .where('fromUserId', isEqualTo: currentUser.uid)
          .where('toUserId', isEqualTo: otherUserId)
          .where('status', isEqualTo: 'pending')
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      print('Error checking request status: $e');
      return false;
    }
  }

  // Sync friend data to ensure consistency
  Future<void> syncFriendData() async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return;

      // Get all friends for current user
      final friendsSnapshot = await _firestore
          .collection('friends')
          .where('user1Id', isEqualTo: currentUser.uid)
          .get();

      for (var doc in friendsSnapshot.docs) {
        final data = doc.data();
        final friendUserId = data['user2Id'];

        // Ensure the reverse relationship exists
        await _firestore
            .collection('friends')
            .doc('${friendUserId}_${currentUser.uid}')
            .set({
              'user1Id': friendUserId,
              'user2Id': currentUser.uid,
              'timestamp': data['timestamp'],
              'acceptedAt': data['acceptedAt'],
            });
      }
    } catch (e) {
      print('Error syncing friend data: $e');
    }
  }

  // Get friend count
  Future<int> getFriendCount() async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return 0;

      final snapshot1 = await _firestore
          .collection('friends')
          .where('user1Id', isEqualTo: currentUser.uid)
          .get();

      final snapshot2 = await _firestore
          .collection('friends')
          .where('user2Id', isEqualTo: currentUser.uid)
          .get();

      return snapshot1.docs.length + snapshot2.docs.length;
    } catch (e) {
      print('Error getting friend count: $e');
      return 0;
    }
  }
}
