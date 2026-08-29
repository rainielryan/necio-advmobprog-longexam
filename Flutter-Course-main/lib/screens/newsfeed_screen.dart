import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../models/post.dart';
import '../models/user.dart';
import '../services/post_service.dart';
import '../services/user_service.dart';
import '../widgets/post_card.dart';

class NewsfeedScreen extends StatefulWidget {
  const NewsfeedScreen({super.key});

  @override
  State<NewsfeedScreen> createState() => _NewsfeedScreenState();
}

class _NewsfeedScreenState extends State<NewsfeedScreen> {
  final List<Map<String, dynamic>> _adPosts = [
    {
      'name': 'Tropical Paradise Resort',
      'userImage': 'assets/images/resort_logo.jpg',
      'content': 'Escape to paradise!',
      'likes': 892,
      'date': 'Sponsored',
      'contentImage': null,
      'carouselImages': [
        'https://images.unsplash.com/photo-1559827260-dc66d52bef19?w=800',
        'https://images.unsplash.com/photo-1540541338287-41700207dee6?w=800',
      ],
    },
    {
      'name': 'FitLife Gym',
      'userImage': 'assets/images/gym_logo.jpg',
      'content': 'Transform your body!',
      'likes': 567,
      'date': 'Sponsored',
      'contentImage': null,
      'carouselImages': [
        'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=800',
      ],
    },
    {
      'name': 'TechGear Pro',
      'userImage': 'assets/images/tech_logo.jpg',
      'content': 'New wireless earbuds!',
      'likes': 1203,
      'date': 'Sponsored',
      'contentImage': null,
      'carouselImages': [
        'https://images.unsplash.com/photo-1590658268037-6bf12165a8df?w=800',
      ],
    },
    {
      'name': 'Gourmet Bites',
      'userImage': 'assets/images/food_logo.jpg',
      'content': 'Delicious meals delivered to your door!',
      'likes': 743,
      'date': 'Sponsored',
      'contentImage': null,
      'carouselImages': [
        'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800',
      ],
    },
  ];

  List<Post> _posts = [];
  Map<int, User> _users = {};
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFeed();
  }

  Future<void> _loadFeed() async {
    try {
      final posts = await PostService().getPosts(limit: 8);
      final userIds = posts.map((post) => post.userId).toSet();
      final users = <int, User>{};
      for (final id in userIds) {
        try {
          users[id] = await UserService().getUserById(id);
        } catch (_) {}
      }

      if (!mounted) return;
      setState(() {
        _posts = posts;
        _users = users;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Widget _buildPost(Post post) {
    final user = _users[post.userId];
    final content =
        post.title.isNotEmpty ? '${post.title}\n\n${post.body}' : post.body;

    return PostCard(
      postId: post.id,
      userName: user != null && user.fullName.isNotEmpty
          ? user.fullName
          : 'User ${post.userId}',
      userImage: user != null && user.image.isNotEmpty
          ? user.image
          : 'assets/images/me.jpg',
      postContent: content,
      numOfLikes: post.likes,
      date: post.createdAt.isNotEmpty ? post.createdAt : 'DummyJSON',
    );
  }

  Widget _buildAdSection(List<Map<String, dynamic>> ads) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: ScreenUtil().setHeight(310),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: ads.length,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            itemBuilder: (context, index) {
              final post = ads[index];
              return Container(
                width: ScreenUtil().setWidth(300),
                margin: const EdgeInsets.only(right: 8, bottom: 4),
                child: PostCard(
                  userName: post['name'],
                  userImage: post['userImage'],
                  postContent: post['content'],
                  numOfLikes: post['likes'],
                  date: post['date'],
                  contentImage: post['contentImage'],
                  carouselImages: post['carouselImages'] != null
                      ? List<String>.from(post['carouselImages'])
                      : null,
                  isAdvertisement: true,
                ),
              );
            },
          ),
        ),
        const Divider(height: 30, thickness: 1),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        body: Center(child: Text(_error!)),
      );
    }

    return Scaffold(
      body: ListView.builder(
        itemCount: _posts.length * 2,
        itemBuilder: (context, index) {
          if (index.isEven) {
            final postIndex = index ~/ 2;
            if (postIndex < _posts.length) {
              return _buildPost(_posts[postIndex]);
            }
          }

          if (_adPosts.isNotEmpty) {
            return _buildAdSection(_adPosts);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
