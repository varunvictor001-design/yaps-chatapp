import 'package:flutter/material.dart';

class ChatBubble extends StatelessWidget {
  final String message;
  final bool isCurrentUser;
  final time;

  const ChatBubble(
      {super.key,
      required this.message,
      required this.isCurrentUser,
      required this.time});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.75,
          minWidth: MediaQuery.sizeOf(context).width * .21),
      decoration: BoxDecoration(
          color: isCurrentUser
              ? Colors.deepPurple.shade500
              : Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(13)),
      padding: isCurrentUser
          ? const EdgeInsets.only(right: 16, left: 13, top: 9, bottom: 9)
          : const EdgeInsets.only(right: 13, left: 16, top: 9, bottom: 9),
      margin: const EdgeInsets.symmetric(vertical: 2.5, horizontal: 25),
      child: Column(
        crossAxisAlignment:
            isCurrentUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
          Text(
            time,
            style: TextStyle(
              fontSize: 12,
            ),
          )
        ],
      ),
    );
  }
}
