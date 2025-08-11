import '../i118n.dart';
import '../global.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import 'package:flutter_chat_ui/flutter_chat_ui.dart';
import 'package:flutter_chat_ui/src/conditional/conditional.dart';
import 'package:flutter_chat_ui/src/widgets/state/inherited_user.dart';
import 'package:flutter_chat_ui/src/widgets/state/inherited_chat_theme.dart';

/// A class that represents image message widget. Supports different
/// aspect ratios, renders blurred image as a background which is visible
/// if the image is narrow, renders image in form of a file if aspect
/// ratio is very small or very big.
class ChatImageMessage extends StatefulWidget {
  /// Creates an image message widget based on [types.ChatImageMessage].
  const ChatImageMessage({
    super.key,
    this.imageHeaders,
    this.imageProviderBuilder,
    required this.message,
    required this.messageWidth,
    required this.bottomWidget,
  });

  final Widget bottomWidget;

  /// See [Chat.imageHeaders].
  final Map<String, String>? imageHeaders;

  /// See [Chat.imageProviderBuilder].
  final ImageProvider Function({
    required String uri,
    required Map<String, String>? imageHeaders,
    required Conditional conditional,
  })? imageProviderBuilder;

  /// [types.ChatImageMessage].
  final types.ImageMessage message;

  /// Maximum message width.
  final int messageWidth;

  @override
  State<ChatImageMessage> createState() => _ImageMessageState();
}

/// [ChatImageMessage] widget state.
class _ImageMessageState extends State<ChatImageMessage> {
  ImageProvider? _image;
  Size _size = Size.zero;
  ImageStream? _stream;
  final settingBox = GlobalData().settingBox;
  final messagesBox = GlobalData().messagesBox;

  @override
  void initState() {
    super.initState();
    _image = widget.imageProviderBuilder != null
        ? widget.imageProviderBuilder!(
            uri: widget.message.uri,
            imageHeaders: widget.imageHeaders,
            conditional: Conditional(),
          )
        : Conditional().getProvider(
            widget.message.uri,
            headers: widget.imageHeaders,
          );
    _size = Size(widget.message.width ?? 0, widget.message.height ?? 0);
  }

  void _getImage() {
    final oldImageStream = _stream;
    _stream = _image?.resolve(createLocalImageConfiguration(context));
    if (_stream?.key == oldImageStream?.key) {
      return;
    }
    final listener = ImageStreamListener(_updateImage);
    oldImageStream?.removeListener(listener);
    _stream?.addListener(listener);
  }

  void _updateImage(ImageInfo info, bool _) {
    setState(() {
      _size = Size(
        info.image.width.toDouble(),
        info.image.height.toDouble(),
      );
    });
    var loadingImageMap = settingBox.get("loadingImageMap", defaultValue: {});
    loadingImageMap.remove(widget.message.uri);
    settingBox.put("loadingImageMap", loadingImageMap);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_size.isEmpty) {
      final roomId = messagesBox.get("currentRoom").id;
      final loadingImageMap =
          settingBox.get("loadingImageMap", defaultValue: {});
      loadingImageMap["roomId"] = roomId;
      if (loadingImageMap[widget.message.uri] == null) {
        loadingImageMap[widget.message.uri] = true;
        settingBox.put("loadingImageMap", loadingImageMap);
      }
      _getImage();
    }
  }

  @override
  void dispose() {
    _stream?.removeListener(ImageStreamListener(_updateImage));
    super.dispose();
  }

  Widget _imageBuilder() {
    final user = InheritedUser.of(context).user;
    if (_size.aspectRatio == 0) {
      return Container(
        color: InheritedChatTheme.of(context).theme.secondaryColor,
        height: _size.height,
        width: _size.width,
      );
    } else if (_size.aspectRatio < 0.1 || _size.aspectRatio > 10) {
      return Container(
        color: user.id == widget.message.author.id
            ? InheritedChatTheme.of(context).theme.primaryColor
            : InheritedChatTheme.of(context).theme.secondaryColor,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 64,
              margin: EdgeInsetsDirectional.fromSTEB(
                InheritedChatTheme.of(context).theme.messageInsetsVertical,
                InheritedChatTheme.of(context).theme.messageInsetsVertical,
                16,
                InheritedChatTheme.of(context).theme.messageInsetsVertical,
              ),
              width: 64,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image(
                  fit: BoxFit.cover,
                  image: _image!,
                ),
              ),
            ),
            Flexible(
              child: Container(
                margin: EdgeInsetsDirectional.fromSTEB(
                  0,
                  InheritedChatTheme.of(context).theme.messageInsetsVertical,
                  InheritedChatTheme.of(context).theme.messageInsetsHorizontal,
                  InheritedChatTheme.of(context).theme.messageInsetsVertical,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.message.name,
                      style: user.id == widget.message.author.id
                          ? InheritedChatTheme.of(context)
                              .theme
                              .sentMessageBodyTextStyle
                          : InheritedChatTheme.of(context)
                              .theme
                              .receivedMessageBodyTextStyle,
                      textWidthBasis: TextWidthBasis.longestLine,
                    ),
                    Container(
                      margin: const EdgeInsets.only(
                        top: 4,
                      ),
                      child: Text(
                        formatBytes(widget.message.size.truncate()),
                        style: user.id == widget.message.author.id
                            ? InheritedChatTheme.of(context)
                                .theme
                                .sentMessageCaptionTextStyle
                            : InheritedChatTheme.of(context)
                                .theme
                                .receivedMessageCaptionTextStyle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      return Container(
        constraints: BoxConstraints(
          maxHeight: widget.messageWidth.toDouble(),
          minWidth: 170,
        ),
        child: AspectRatio(
          aspectRatio: _size.aspectRatio > 0 ? _size.aspectRatio : 1,
          child: Image(
            fit: BoxFit.contain,
            image: _image!,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = InheritedUser.of(context).user;
    final message = widget.message;

    if (_size.isEmpty) {
      return const Padding(
          padding: EdgeInsets.all(8),
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
            ),
          ));
    }
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: _size.width,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: message.author.id == user.id
              ? InheritedChatTheme.of(context).theme.primaryColor
              : InheritedChatTheme.of(context).theme.secondaryColor,
        ),
        width: _size.height > widget.messageWidth.toDouble()
            ? (widget.messageWidth.toDouble() * _size.width) / _size.height
            : _size.width,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (message.metadata?['text'].isNotEmpty)
                      Text(
                        message.metadata!['text'],
                        style: const TextStyle(color: Colors.white),
                      ),
                    if (message.metadata?['text'].isNotEmpty)
                      const SizedBox(
                        height: 10,
                      ),
                    _imageBuilder(),
                  ],
                ),
              ),
              Positioned(bottom: 8, right: 6, child: widget.bottomWidget)
            ],
          ),
        ),
      ),
    );
  }
}
