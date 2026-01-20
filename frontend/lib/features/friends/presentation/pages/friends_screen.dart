import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:frontend/base.dart';
import 'package:frontend/shared_components/bottom_nav_bar.dart';
import 'package:frontend/features/friends/services/friends_service.dart';
import 'package:frontend/services/navigation_service.dart';
import 'package:frontend/routes/routes.dart';
import 'package:frontend/ui/avatars/user_avatar.dart';
import 'package:frontend/ui/buttons/primary_button.dart';
import 'package:frontend/controller/navigation_controller.dart';


class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FriendsService _friendsService = FriendsService();
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // Sync friend data when screen loads to ensure consistency
    _friendsService.syncFriendData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onNavTap(int index) {
    if (index == 3) return; // Already on Friends
    NavigationController.goToTab(context, index);
  }

  Future<void> _searchUsers(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    final results = await _friendsService.searchUsers(query);
    setState(() {
      _searchResults = results;
      _isSearching = false;
    });
  }

  Future<void> _sendFriendRequest(String userId) async {
    final success = await _friendsService.sendFriendRequest(userId);
    if (success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Friend request sent!')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to send friend request')),
      );
    }
  }

  Future<void> _acceptRequest(String requestId) async {
    final success = await _friendsService.acceptFriendRequest(requestId);
    if (success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Friend request accepted!')));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to accept request')));
    }
  }

  Future<void> _denyRequest(String requestId) async {
    final success = await _friendsService.denyFriendRequest(requestId);
    if (success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Friend request denied')));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to deny request')));
    }
  }

  Future<void> _removeFriend(String friendUserId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.all(16),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 400),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Remove Friend',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Are you sure you want to remove this friend?',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white70,
                          ),
                          child: const Text('Cancel'),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Remove'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    if (confirmed == true) {
      final success = await _friendsService.removeFriend(friendUserId);
      if (success) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Friend removed')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to remove friend')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      showAppBar: true,
      title: 'Friends',
      bottomNav: BottomNavBar(currentIndex: 3, onTap: _onNavTap),
      child: Column(
        children: [
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              labelColor: Theme.of(context).colorScheme.primary,
              unselectedLabelColor: Colors.grey,
              indicatorColor: Theme.of(context).colorScheme.primary,
              tabs: const [
                Tab(text: 'Search'),
                Tab(text: 'Requests'),
                Tab(text: 'Friends'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildSearchTab(),
                _buildRequestsTab(),
                _buildFriendsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search by username...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _searchUsers('');
                      },
                    )
                  : null,
            ),
            onChanged: (value) {
              _searchUsers(value);
            },
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _isSearching
                ? const Center(child: CircularProgressIndicator())
                : _searchResults.isEmpty
                ? const Center(
                    child: Text(
                      'Search for users to add as friends',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    itemCount: _searchResults.length,
                    itemBuilder: (context, index) {
                      final user = _searchResults[index];
                      return FutureBuilder<bool>(
                        future: _friendsService.areFriends(user['uid']),
                        builder: (context, snapshot) {
                          final isFriend = snapshot.data ?? false;
                          return FutureBuilder<bool>(
                            future: _friendsService.isRequestPending(
                              user['uid'],
                            ),
                            builder: (context, requestSnapshot) {
                              final isRequestPending =
                                  requestSnapshot.data ?? false;
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  leading: UserAvatar(
                                    key: Key('user_avatar_${user['uid']}'),
                                    initials: user['username'][0].toUpperCase(),
                                    size: 40,
                                  ),
                                  title: Text(user['username']),
                                  subtitle: Text(user['displayName'] ?? ''),
                                  trailing: isFriend
                                      ? const Chip(
                                          label: Text('Friends'),
                                          backgroundColor: Colors.green,
                                          labelStyle: TextStyle(
                                            color: Colors.white,
                                          ),
                                        )
                                      : isRequestPending
                                      ? const Chip(
                                          label: Text('Request Sent'),
                                          backgroundColor: Colors.blue,
                                          labelStyle: TextStyle(
                                            color: Colors.white,
                                          ),
                                        )
                                      : PrimaryButton(
                                          key: Key('add_friend_${user['uid']}'),
                                          label: 'Add Friend',
                                          onPressed: () => _sendFriendRequest(user['uid']),
                                        ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestsTab() {
    return RefreshIndicator(
      onRefresh: () async {
        await _friendsService.syncFriendData();
      },
      child: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _friendsService.getIncomingRequests(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final requests = snapshot.data ?? [];

          if (requests.isEmpty) {
            return const Center(
              child: Text(
                'No pending friend requests',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: UserAvatar(
                    key: Key('request_avatar_${request['requestId']}'),
                    initials: request['username'][0].toUpperCase(),
                    size: 40,
                  ),
                  title: Text(request['username']),
                  subtitle: Text(request['displayName'] ?? ''),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PrimaryButton(
                        key: Key('accept_request_${request['requestId']}'),
                        label: 'Accept',
                        onPressed: () => _acceptRequest(request['requestId']),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () => _denyRequest(request['requestId']),
                        child: const Text('Deny'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildFriendsTab() {
    return RefreshIndicator(
      onRefresh: () async {
        await _friendsService.syncFriendData();
      },
      child: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _friendsService.getFriends(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final friends = snapshot.data ?? [];

          if (friends.isEmpty) {
            return const Center(
              child: Text(
                'No friends yet. Search for users to add friends!',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: friends.length,
            itemBuilder: (context, index) {
              final friend = friends[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: UserAvatar(
                    key: Key('friend_avatar_${friend['uid']}'),
                    initials: friend['username'][0].toUpperCase(),
                    size: 40,
                  ),
                  title: Text(friend['username']),
                  subtitle: Text(friend['displayName'] ?? ''),
                  trailing: IconButton(
                    icon: const Icon(Icons.person_remove, color: Colors.red),
                    onPressed: () => _removeFriend(friend['uid']),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
