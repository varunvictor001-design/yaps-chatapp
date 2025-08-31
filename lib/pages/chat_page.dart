import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yaps/components/chat_bubble.dart';
import 'package:yaps/components/my_textfield.dart';
import 'package:yaps/services/auth/auth_service.dart';
import 'package:yaps/services/chat/chat_service.dart';
import 'package:flutter/material.dart';

class ChatPage extends StatefulWidget {
  final String receiverEmail;
  final String receiverID;

  ChatPage({super.key, required this.receiverEmail, required this.receiverID});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ChatService _chatService = ChatService();
  final AuthService _authService = AuthService();

  FocusNode myFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    myFocusNode.addListener(() {
      if (myFocusNode.hasFocus) {
        Future.delayed(
          const Duration(milliseconds: 100),
          () => scroll(),
        );
      }
    });

    Future.delayed(const Duration(milliseconds: 100), () => scroll());
  }

  @override
  void dispose() {
    myFocusNode.dispose();
    _messageController.dispose();
    super.dispose();
  }

  final ScrollController _scrollController = ScrollController();

  void sendMessage() async {
    if (_messageController.text.isNotEmpty) {
      await _chatService.sendMessage(
          widget.receiverID, _messageController.text);

      _messageController.clear();
      scroll();
    }
  }

  void scroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.grey,
        title: Text(widget.receiverEmail),
        leading: IconButton(
          icon: Icon(Icons.chevron_left),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.only(bottom: 13.0),
        child: Column(
          children: [
            Expanded(
              child: _buildMessageList(),
            ),
            _buildUserInput(context)
          ],
        ),
      ),
    );
  }

  Widget _buildMessageList() {
    String senderID = _authService.getCurrentUser()!.uid;
    return StreamBuilder(
        stream: _chatService.getMessages(widget.receiverID, senderID),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Text("Error");
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Text("Loading...");
          }

          return ListView(
            controller: _scrollController,
            children: snapshot.data!.docs
                .map((doc) => _buildMessageItem(doc))
                .toList(),
          );
        });
  }

  Widget _buildMessageItem(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    bool isCurrentUser = data['senderID'] == _authService.getCurrentUser()!.uid;
    var alignment =
        isCurrentUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;

    Timestamp t = data['timestamp'] as Timestamp;
    DateTime time = t.toDate();
    String timeText;
    if (time.hour.toString().length == 2) {
      if (time.minute.toString().length == 2) {
        timeText = ('${time.hour}:${time.minute}').toString();
      } else {
        timeText = ('${time.hour}:0${time.minute}').toString();
      }
    } else {
      if (time.minute.toString().length == 2) {
        timeText = ('0${time.hour}:${time.minute}').toString();
      } else {
        timeText = ('0${time.hour}:0${time.minute}').toString();
      }
    }

    return Column(crossAxisAlignment: alignment, children: [
      ChatBubble(
        message: data['message'],
        isCurrentUser: isCurrentUser,
        time: timeText,
      ),
    ]);
  }

  Widget _buildUserInput(BuildContext context) {
    return Row(
      children: [
        Expanded(
            child: MyTextField(
                hintText: "Type a Message",
                obscure: false,
                focusNode: myFocusNode,
                controller: _messageController)),
        Padding(
          padding: const EdgeInsets.only(right: 13.0),
          child: Container(
            decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondary,
                borderRadius: BorderRadius.circular(27)),
            child: IconButton(
              onPressed: sendMessage,
              icon: Icon(Icons.send_rounded),
              iconSize: 27,
              padding: EdgeInsets.only(left: 5),
            ),
          ),
        )
      ],
    );
  }
}
