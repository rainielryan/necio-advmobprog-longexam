import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:necio_mobprog/widgets/custom_button.dart';
import 'package:necio_mobprog/widgets/custom_font.dart';
import 'package:necio_mobprog/widgets/post_card.dart';

import '../models/post.dart';
import '../models/user.dart';
import '../services/post_service.dart';
import '../services/user_service.dart';

class ProfileScreen extends StatefulWidget {
  final String username;

  const ProfileScreen({super.key, required this.username});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserService _userService = UserService();
  final PostService _postService = PostService();

  User? _user;
  List<Post> _posts = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProfilePosts();
  }

  // Enhancement 2: Loads DummyJSON posts for the logged-in userId and shows them on Profile.
  Future<void> _loadProfilePosts() async {
    try {
      final savedUser = await _userService.getSavedUser();
      User? user = savedUser;
      if (savedUser != null) {
        try {
          user = await _userService.getUserById(savedUser.id);
        } catch (_) {
          user = savedUser;
        }
      }

      List<Post> posts = [];
      if (user != null) {
        posts = await _postService.getPostsByUserId(user.id);
      }

      if (!mounted) return;
      setState(() {
        _user = user;
        _posts = posts;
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

  String get _displayName {
    if (_user == null) return widget.username;
    return _user!.fullName.isNotEmpty ? _user!.fullName : _user!.username;
  }

  ImageProvider get _avatarImage {
    final image = _user?.image ?? '';
    if (image.startsWith('http://') || image.startsWith('https://')) {
      return NetworkImage(image);
    }
    return const AssetImage('assets/images/me.jpg');
  }

  Widget _buildPostsTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: CustomFont(
          text: _error!,
          fontSize: ScreenUtil().setSp(14),
          color: Colors.red,
        ),
      );
    }
    if (_posts.isEmpty) {
      return Center(
        child: CustomFont(
          text: 'No posts yet',
          fontSize: ScreenUtil().setSp(14),
          color: Colors.grey,
        ),
      );
    }

    return ListView.builder(
      itemCount: _posts.length,
      itemBuilder: (context, index) {
        final post = _posts[index];
        final content = post.title.isNotEmpty
            ? '${post.title}\n\n${post.body}'
            : post.body;
        return PostCard(
          postId: post.id,
          userName: _displayName,
          userImage: _user?.image.isNotEmpty == true
              ? _user!.image
              : 'assets/images/me.jpg',
          postContent: content,
          date: post.createdAt.isNotEmpty ? post.createdAt : 'DummyJSON',
          numOfLikes: post.likes,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Container(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      image: const DecorationImage(
                        image: AssetImage('assets/images/coverphoto.jpg'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -50,
                    left: ScreenUtil().setWidth(20),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundImage: _avatarImage,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: CircleAvatar(
                            radius: 15,
                            backgroundColor: Colors.grey[300],
                            child: const Icon(
                              Icons.camera_alt,
                              size: 16,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: ScreenUtil().setHeight(55)),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: ScreenUtil().setWidth(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomFont(
                      text: _displayName,
                      fontWeight: FontWeight.bold,
                      fontSize: ScreenUtil().setSp(20),
                      color: Theme.of(context).textTheme.bodyLarge?.color ??
                          Colors.black,
                    ),
                    SizedBox(height: ScreenUtil().setHeight(5)),
                    Row(
                      children: [
                        CustomFont(
                          text: '${_posts.length}',
                          fontSize: ScreenUtil().setSp(15),
                          color: Theme.of(context).textTheme.bodyLarge?.color ??
                              Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                        SizedBox(width: ScreenUtil().setWidth(10)),
                        CustomFont(
                          text: _posts.length == 1 ? 'post' : 'posts',
                          fontSize: ScreenUtil().setSp(15),
                          color: Colors.grey,
                          fontWeight: FontWeight.w100,
                        ),
                      ],
                    ),
                    SizedBox(height: ScreenUtil().setHeight(10)),
                    Row(
                      children: [
                        CustomButton(buttonName: 'Follow', onPressed: () {}),
                        SizedBox(width: ScreenUtil().setWidth(10)),
                        CustomButton(
                          buttonName: 'Message',
                          onPressed: () {},
                          buttonType: 'outlined',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: ScreenUtil().setHeight(10)),
              TabBar(
                indicatorColor: Colors.blue,
                tabs: [
                  Tab(
                    child: CustomFont(
                      text: 'Posts',
                      fontSize: ScreenUtil().setSp(15),
                      color: Theme.of(context).textTheme.bodyLarge?.color ??
                          Colors.black,
                    ),
                  ),
                  Tab(
                    child: CustomFont(
                      text: 'About',
                      fontSize: ScreenUtil().setSp(15),
                      color: Theme.of(context).textTheme.bodyLarge?.color ??
                          Colors.black,
                    ),
                  ),
                  Tab(
                    child: CustomFont(
                      text: 'Photos',
                      fontSize: ScreenUtil().setSp(15),
                      color: Theme.of(context).textTheme.bodyLarge?.color ??
                          Colors.black,
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: ScreenUtil().setHeight(2000),
                child: TabBarView(
                  children: [
                    _buildPostsTab(),
                    Padding(
                      padding: EdgeInsets.all(ScreenUtil().setSp(15)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomFont(
                            text: 'Details',
                            fontWeight: FontWeight.bold,
                            fontSize: ScreenUtil().setSp(20),
                            color: Theme.of(context).textTheme.bodyLarge?.color ??
                                Colors.black,
                          ),
                          SizedBox(height: ScreenUtil().setHeight(15)),
                          Row(
                            children: [
                              Icon(
                                Icons.person,
                                color: Colors.grey,
                                size: ScreenUtil().setSp(20),
                              ),
                              SizedBox(width: ScreenUtil().setWidth(10)),
                              CustomFont(
                                text: _user?.username ?? widget.username,
                                fontSize: ScreenUtil().setSp(15),
                                color: Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.color ??
                                    Colors.black,
                              ),
                            ],
                          ),
                          SizedBox(height: ScreenUtil().setHeight(15)),
                          Row(
                            children: [
                              Icon(
                                Icons.school,
                                color: Colors.grey,
                                size: ScreenUtil().setSp(20),
                              ),
                              SizedBox(width: ScreenUtil().setWidth(10)),
                              Expanded(
                                child: CustomFont(
                                  text: _user != null &&
                                          _user!.university.isNotEmpty
                                      ? 'Studies at ${_user!.university}'
                                      : 'Studies at National University',
                                  fontSize: ScreenUtil().setSp(15),
                                  color: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.color ??
                                      Colors.black,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: ScreenUtil().setHeight(15)),
                          Row(
                            children: [
                              Icon(
                                Icons.email,
                                color: Colors.grey,
                                size: ScreenUtil().setSp(20),
                              ),
                              SizedBox(width: ScreenUtil().setWidth(10)),
                              Expanded(
                                child: CustomFont(
                                  text: _user?.email.isNotEmpty == true
                                      ? _user!.email
                                      : 'No email',
                                  fontSize: ScreenUtil().setSp(15),
                                  color: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.color ??
                                      Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      padding: const EdgeInsets.all(10),
                      children: [
                        Image.asset('assets/images/me.jpg', fit: BoxFit.cover),
                        Image.asset(
                          'assets/images/scenery.jpg',
                          fit: BoxFit.cover,
                        ),
                        Image.asset(
                          'assets/images/olaf.jpg',
                          fit: BoxFit.cover,
                        ),
                        Image.asset('assets/images/r34.jpg', fit: BoxFit.cover),
                        Image.asset(
                          'assets/images/japan.jpg',
                          fit: BoxFit.cover,
                        ),
                        Image.asset(
                          'assets/images/cats.jpg',
                          fit: BoxFit.cover,
                        ),
                        Image.asset(
                          'assets/images/mtfuji.jpg',
                          fit: BoxFit.cover,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
