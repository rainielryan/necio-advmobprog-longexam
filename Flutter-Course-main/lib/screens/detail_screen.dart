import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:necio_mobprog/constants.dart';
import '../models/comment.dart';
import '../services/comment_service.dart';
import '../services/user_service.dart';
import '../widgets/custom_font.dart';

class DetailScreen extends StatefulWidget {
  final String userName;
  final String userImage;
  final String postContent;
  final String date;
  final int numOfLikes;
  final String contentImage;
  final int postId;

  const DetailScreen({
    super.key,
    required this.userName,
    this.userImage = '',
    required this.postContent,
    this.numOfLikes = 0,
    required this.date,
    this.contentImage = '',
    this.postId = 0,
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final CommentService _commentService = CommentService();
  final UserService _userService = UserService();
  final TextEditingController _commentController = TextEditingController();

  late int currentLikes;
  bool isLiked = false;
  List<Comment> _comments = [];
  bool _isLoadingComments = true;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    currentLikes = widget.numOfLikes;
    _loadComments();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  // Enhancement 3: Loads DummyJSON comments for this post and shows them in the UI.
  Future<void> _loadComments() async {
    if (widget.postId == 0) {
      setState(() => _isLoadingComments = false);
      return;
    }

    try {
      final comments = await _commentService.getCommentsByPost(widget.postId);
      if (!mounted) return;
      setState(() {
        _comments = comments;
        _isLoadingComments = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingComments = false);
    }
  }

  // Enhancement 3: Sends a new comment to DummyJSON and adds it to this post's list.
  Future<void> _addComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty || widget.postId == 0 || _isSending) return;

    final savedUser = await _userService.getSavedUser();
    if (savedUser == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to comment.')),
      );
      return;
    }

    setState(() => _isSending = true);

    try {
      final added = await _commentService.addComment(
        body: text,
        postId: widget.postId,
        userId: savedUser.id,
      );

      final comment = added.user.fullName.isEmpty
          ? Comment(
              id: added.id,
              body: added.body,
              postId: added.postId,
              likes: added.likes,
              user: CommentUser(
                id: savedUser.id,
                username: savedUser.username,
                fullName: savedUser.fullName.isNotEmpty
                    ? savedUser.fullName
                    : savedUser.username,
              ),
            )
          : added;

      if (!mounted) return;
      setState(() {
        _comments.insert(0, comment);
        _commentController.clear();
        _isSending = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Enhancement 3: Toggles the like button on the post detail screen.
  void _toggleLike() {
    setState(() {
      if (isLiked) {
        currentLikes--;
        isLiked = false;
      } else {
        currentLikes++;
        isLiked = true;
      }
    });
  }

  bool _isNetwork(String path) {
    return path.startsWith('http://') || path.startsWith('https://');
  }

  ImageProvider? _avatar(String path) {
    if (path.isEmpty) return null;
    if (_isNetwork(path)) return NetworkImage(path);
    return AssetImage(path);
  }

  Widget _buildComments() {
    if (_isLoadingComments) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_comments.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(ScreenUtil().setSp(20)),
        child: CustomFont(
          text: 'No comments yet. Be the first to comment.',
          fontSize: ScreenUtil().setSp(14),
          color: Colors.grey,
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _comments.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final comment = _comments[index];
        final name = comment.user.fullName.isNotEmpty
            ? comment.user.fullName
            : comment.user.username;
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: FB_SECONDARY,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: const TextStyle(color: Colors.white),
            ),
          ),
          title: CustomFont(
            text: name,
            fontSize: ScreenUtil().setSp(14),
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
          subtitle: CustomFont(
            text: comment.body,
            fontSize: ScreenUtil().setSp(13),
            color: Colors.black87,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final avatar = _avatar(widget.userImage);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        iconTheme: const IconThemeData(color: FB_TEXT_COLOR_WHITE),
        backgroundColor: FB_DARK_PRIMARY,
        foregroundColor: FB_TEXT_COLOR_WHITE,
        elevation: 2,
        title: CustomFont(
          text: widget.userName,
          fontSize: ScreenUtil().setSp(20),
          color: FB_TEXT_COLOR_WHITE,
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  if (widget.contentImage.isNotEmpty)
                    _isNetwork(widget.contentImage)
                        ? Image.network(widget.contentImage, fit: BoxFit.cover)
                        : Image.asset(widget.contentImage, fit: BoxFit.cover),
                  SizedBox(height: ScreenUtil().setHeight(20)),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: ScreenUtil().setWidth(20),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        avatar == null
                            ? const Icon(Icons.person)
                            : CircleAvatar(
                                radius: ScreenUtil().setSp(25),
                                backgroundImage: avatar,
                              ),
                        SizedBox(width: ScreenUtil().setWidth(10)),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomFont(
                              text: widget.userName,
                              fontSize: ScreenUtil().setSp(20),
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                            Row(
                              children: [
                                CustomFont(
                                  text: widget.date,
                                  fontSize: ScreenUtil().setSp(15),
                                  color: Colors.grey,
                                ),
                                SizedBox(width: ScreenUtil().setWidth(3)),
                                Icon(
                                  Icons.public,
                                  color: Colors.grey,
                                  size: ScreenUtil().setSp(18),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Spacer(),
                        const Icon(Icons.more_horiz),
                      ],
                    ),
                  ),
                  SizedBox(height: ScreenUtil().setHeight(15)),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: ScreenUtil().setWidth(20),
                    ),
                    alignment: Alignment.centerLeft,
                    child: CustomFont(
                      text: widget.postContent,
                      fontSize: ScreenUtil().setSp(18),
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: ScreenUtil().setHeight(20)),
                  const Divider(),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: ScreenUtil().setWidth(20),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton.icon(
                          onPressed: _toggleLike,
                          icon: Icon(
                            isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
                            color: isLiked ? FB_PRIMARY : FB_DARK_PRIMARY,
                          ),
                          label: CustomFont(
                            text: (currentLikes == 0)
                                ? 'Like'
                                : currentLikes.toString(),
                            fontSize: ScreenUtil().setSp(12),
                            color: isLiked ? FB_PRIMARY : FB_DARK_PRIMARY,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.comment, color: FB_DARK_PRIMARY),
                          label: CustomFont(
                            text: '${_comments.length}',
                            fontSize: ScreenUtil().setSp(12),
                            color: FB_DARK_PRIMARY,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.share, color: FB_DARK_PRIMARY),
                          label: CustomFont(
                            text: 'Share',
                            fontSize: ScreenUtil().setSp(12),
                            color: FB_DARK_PRIMARY,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: ScreenUtil().setWidth(20),
                      vertical: ScreenUtil().setHeight(8),
                    ),
                    child: CustomFont(
                      text: 'Comments',
                      fontSize: ScreenUtil().setSp(16),
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  _buildComments(),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                ScreenUtil().setWidth(12),
                8,
                ScreenUtil().setWidth(8),
                8,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      decoration: InputDecoration(
                        hintText: 'Write a comment...',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _isSending ? null : _addComment,
                    icon: _isSending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send, color: FB_DARK_PRIMARY),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
