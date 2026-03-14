import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fynger/data/repository/feed_repository.dart';
import 'package:fynger/widgets/post_widget.dart';
import 'package:fynger/widgets/fynger_title.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FeedRepository _feedRepository = FeedRepository();
  FeedSortOption _currentSortOption = FeedSortOption.chronological;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        title: const FyngerTitle(),
        leading: Transform.translate(
          offset: const Offset(0, -2),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {},
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                child: const Icon(
                  CupertinoIcons.videocam_circle,
                  color: Colors.black,
                  size: 28,
                ),
              ),
            ),
          ),
        ),
        actions: [
          Transform.translate(
            offset: const Offset(0, -2),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {},
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  child: const Icon(
                    CupertinoIcons.heart,
                    color: Colors.black,
                    size: 28,
                  ),
                ),
              ),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -2),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {},
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  child: const Icon(
                    CupertinoIcons.chat_bubble_2,
                    color: Colors.black,
                    size: 28,
                  ),
                ),
              ),
            ),
          ),
        ],
        backgroundColor: const Color(0xffFAFAFA),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    // Use stream builder for real-time updates with all sort options
    return StreamBuilder<QuerySnapshot>(
      stream: _feedRepository.getPostsStream(sortOption: _currentSortOption),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Error: ${snapshot.error}',
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                CupertinoButton(
                  onPressed: () => setState(() {}),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Text(
              'No posts available',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final postData = snapshot.data!.docs[index].data() as Map<String, dynamic>;
            return PostWidget(postData);
          },
        );
      },
    );
  }
}
