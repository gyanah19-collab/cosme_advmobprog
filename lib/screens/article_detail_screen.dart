import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/article_model.dart';
import '../services/article_service.dart';
import '../widgets/custom_text.dart';

class ArticleDetailScreen
    extends StatefulWidget {
  const ArticleDetailScreen({
    super.key,
    required this.article,
  });

  final Article article;

  @override
  State<ArticleDetailScreen>
      createState() =>
          _ArticleDetailScreenState();
}

class _ArticleDetailScreenState
    extends State<ArticleDetailScreen> {
  final ArticleService _service =
      ArticleService();

  late Future<SourceMetadata>
      _metadataFuture;

  bool _liked = false;
  int _commentCount = 0;

  @override
  void initState() {
    super.initState();

    _metadataFuture =
        _service.getLiveMetadata(
      widget.article,
    );
  }

  @override
  void dispose() {
    _service.dispose();

    super.dispose();
  }

  Future<void> _openOriginal() async {
    final uri =
        Uri.parse(widget.article.url);

    final launched = await launchUrl(
      uri,
      mode:
          LaunchMode.externalApplication,
    );

    if (!launched && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Could not open the original source.',
          ),
        ),
      );
    }
  }

  void _retryMetadata() {
    setState(() {
      _metadataFuture =
          _service.getLiveMetadata(
        widget.article,
      );
    });
  }

  void _showCommentSheet() {
    final controller =
        TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return Padding(
          padding:
              EdgeInsets.fromLTRB(
            20,
            8,
            20,
            MediaQuery.viewInsetsOf(
                      sheetContext,
                    ).bottom +
                20,
          ),
          child: Column(
            mainAxisSize:
                MainAxisSize.min,
            crossAxisAlignment:
                CrossAxisAlignment
                    .start,
            children: [
              const CustomText(
                text:
                    'Add a comment',
                fontSize: 18,
                fontWeight:
                    FontWeight.w800,
              ),
              const SizedBox(
                height: 12,
              ),
              TextField(
                controller: controller,
                autofocus: true,
                minLines: 3,
                maxLines: 5,
                decoration:
                    const InputDecoration(
                  hintText:
                      'Write your thoughts...',
                  alignLabelWithHint:
                      true,
                ),
              ),
              const SizedBox(
                height: 14,
              ),
              SizedBox(
                width:
                    double.infinity,
                child:
                    FilledButton.icon(
                  onPressed: () {
                    if (controller
                        .text
                        .trim()
                        .isEmpty) {
                      return;
                    }

                    setState(() {
                      _commentCount +=
                          1;
                    });

                    Navigator.pop(
                      sheetContext,
                    );

                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Comment added locally for this demo.',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.send_rounded,
                  ),
                  label:
                      const Text(
                    'Post comment',
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ).whenComplete(
      controller.dispose,
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final article =
        widget.article;

    final colorScheme =
        Theme.of(context).colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 300,
            foregroundColor:
                Colors.white,
            backgroundColor:
                colorScheme.primary,
            flexibleSpace:
                FlexibleSpaceBar(
              background:
                  _HeroArtwork(
                article: article,
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding:
                  const EdgeInsets
                      .fromLTRB(
                20,
                22,
                20,
                34,
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _Badge(
                        text:
                            article.kindLabel,
                        background:
                            colorScheme
                                .primaryContainer,
                        foreground:
                            colorScheme
                                .onPrimaryContainer,
                      ),
                      _Badge(
                        text:
                            article.category,
                        background:
                            colorScheme
                                .secondaryContainer,
                        foreground:
                            colorScheme
                                .onSecondaryContainer,
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 14,
                  ),

                  CustomText(
                    text:
                        article.title,
                    fontSize: 27,
                    fontWeight:
                        FontWeight.w900,
                    height: 1.16,
                  ),

                  const SizedBox(
                    height: 16,
                  ),

                  _SourceRow(
                    article: article,
                  ),

                  const SizedBox(
                    height: 22,
                  ),

                  Divider(
                    color:
                        colorScheme
                            .outlineVariant,
                  ),

                  const SizedBox(
                    height: 18,
                  ),

                  const CustomText(
                    text: 'Overview',
                    fontSize: 18,
                    fontWeight:
                        FontWeight.w800,
                  ),

                  const SizedBox(
                    height: 9,
                  ),

                  CustomText(
                    text:
                        article.summary,
                    fontSize: 15.5,
                    height: 1.62,
                    color:
                        colorScheme
                            .onSurface,
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  Container(
                    padding:
                        const EdgeInsets
                            .all(15),
                    decoration:
                        BoxDecoration(
                      color: colorScheme
                          .surfaceContainerHighest
                          .withValues(
                        alpha: 0.55,
                      ),
                      borderRadius:
                          BorderRadius
                              .circular(
                        16,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        Icon(
                          Icons
                              .info_outline_rounded,
                          color:
                              colorScheme
                                  .primary,
                        ),
                        const SizedBox(
                          width: 10,
                        ),
                        Expanded(
                          child:
                              CustomText(
                            text: article
                                        .kind ==
                                    ArticleKind
                                        .petition
                                ? 'This item is a petition, not a news report. The overview summarizes the petition organizers\' stated position. Open the original source to read the complete petition and supporting claims.'
                                : 'This app displays a short overview and source information rather than reproducing the complete publication. Open the original source for the full article and context.',
                            fontSize:
                                12.5,
                            height: 1.48,
                            color:
                                colorScheme
                                    .onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(
                    height: 24,
                  ),

                  const CustomText(
                    text:
                        'Live source preview',
                    fontSize: 18,
                    fontWeight:
                        FontWeight.w800,
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  _LiveMetadataCard(
                    future:
                        _metadataFuture,
                    article: article,
                    onRetry:
                        _retryMetadata,
                  ),

                  const SizedBox(
                    height: 22,
                  ),

                  SizedBox(
                    width:
                        double.infinity,
                    child:
                        FilledButton.icon(
                      onPressed:
                          _openOriginal,
                      icon: const Icon(
                        Icons
                            .open_in_new_rounded,
                      ),
                      label: Text(
                        article.kind ==
                                ArticleKind
                                    .petition
                            ? 'Open Original Petition'
                            : 'Read Original Source',
                      ),
                      style:
                          FilledButton
                              .styleFrom(
                        padding:
                            const EdgeInsets
                                .symmetric(
                          vertical: 15,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 16,
                  ),

                  Row(
                    children: [
                      Expanded(
                        child:
                            OutlinedButton
                                .icon(
                          onPressed: () {
                            setState(() {
                              _liked =
                                  !_liked;
                            });
                          },
                          icon: Icon(
                            _liked
                                ? Icons
                                    .favorite_rounded
                                : Icons
                                    .favorite_border_rounded,
                          ),
                          label: Text(
                            _liked
                                ? 'Liked'
                                : 'Like',
                          ),
                        ),
                      ),
                      const SizedBox(
                        width: 10,
                      ),
                      Expanded(
                        child:
                            OutlinedButton
                                .icon(
                          onPressed:
                              _showCommentSheet,
                          icon:
                              const Icon(
                            Icons
                                .chat_bubble_outline_rounded,
                          ),
                          label: Text(
                            _commentCount ==
                                    0
                                ? 'Comment'
                                : 'Comment ($_commentCount)',
                          ),
                        ),
                      ),
                    ],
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

class _HeroArtwork
    extends StatelessWidget {
  const _HeroArtwork({
    required this.article,
  });

  final Article article;

  @override
  Widget build(
    BuildContext context,
  ) {
    final colorScheme =
        Theme.of(context).colorScheme;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Always use the saved local
        // photo instead of depending on
        // live metadata for the hero.
        Image.asset(
          article.imagePath,
          fit: BoxFit.cover,
          errorBuilder: (
            context,
            error,
            stackTrace,
          ) {
            return Container(
              color:
                  colorScheme.primary,
              alignment:
                  Alignment.center,
              child: Icon(
                article.kind ==
                        ArticleKind
                            .petition
                    ? Icons
                        .campaign_rounded
                    : Icons
                        .newspaper_rounded,
                color: Colors.white,
                size: 72,
              ),
            );
          },
        ),

        const DecoratedBox(
          decoration: BoxDecoration(
            gradient:
                LinearGradient(
              begin:
                  Alignment.topCenter,
              end:
                  Alignment.bottomCenter,
              colors: [
                Colors.black12,
                Colors.black12,
                Colors.black87,
              ],
            ),
          ),
        ),

        Positioned(
          left: 20,
          right: 20,
          bottom: 18,
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment:
                      Alignment
                          .bottomLeft,
                  child: Container(
                    padding:
                        const EdgeInsets
                            .symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration:
                        BoxDecoration(
                      color:
                          Colors.black
                              .withValues(
                        alpha: 0.58,
                      ),
                      borderRadius:
                          BorderRadius
                              .circular(
                        999,
                      ),
                    ),
                    child:
                        CustomText(
                      text:
                          article.source,
                      fontSize: 11,
                      fontWeight:
                          FontWeight
                              .w800,
                      color:
                          Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SourceRow
    extends StatelessWidget {
  const _SourceRow({
    required this.article,
  });

  final Article article;

  @override
  Widget build(
    BuildContext context,
  ) {
    final colorScheme =
        Theme.of(context).colorScheme;

    final information =
        <String>[
      if (article.author != null &&
          article.author!
              .trim()
              .isNotEmpty)
        article.author!,
      if (article.publishedDate !=
              null &&
          article.publishedDate!
              .trim()
              .isNotEmpty)
        article.publishedDate!,
    ];

    return Row(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor:
              colorScheme
                  .primaryContainer,
          child: Icon(
            Icons.public_rounded,
            color:
                colorScheme
                    .onPrimaryContainer,
          ),
        ),
        const SizedBox(
          width: 11,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment
                    .start,
            children: [
              CustomText(
                text:
                    article.source,
                fontSize: 13.5,
                fontWeight:
                    FontWeight.w800,
              ),
              if (information
                  .isNotEmpty) ...[
                const SizedBox(
                  height: 2,
                ),
                CustomText(
                  text:
                      information.join(
                    ' • ',
                  ),
                  fontSize: 11.5,
                  color:
                      colorScheme
                          .onSurfaceVariant,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _LiveMetadataCard
    extends StatelessWidget {
  const _LiveMetadataCard({
    required this.future,
    required this.article,
    required this.onRetry,
  });

  final Future<SourceMetadata> future;
  final Article article;
  final VoidCallback onRetry;

  @override
  Widget build(
    BuildContext context,
  ) {
    final colorScheme =
        Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding:
            const EdgeInsets.all(16),
        child:
            FutureBuilder<
                SourceMetadata>(
          future: future,
          builder: (
            context,
            snapshot,
          ) {
            if (snapshot
                    .connectionState ==
                ConnectionState
                    .waiting) {
              return const Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child:
                        CircularProgressIndicator(
                      strokeWidth: 2.2,
                    ),
                  ),
                  SizedBox(
                    width: 12,
                  ),
                  Expanded(
                    child: Text(
                      'Checking the original source metadata...',
                    ),
                  ),
                ],
              );
            }

            if (snapshot.hasError) {
              return Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                children: [
                  Row(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [
                      Icon(
                        Icons
                            .cloud_off_rounded,
                        color:
                            colorScheme
                                .primary,
                      ),
                      const SizedBox(
                        width: 10,
                      ),
                      Expanded(
                        child:
                            CustomText(
                          text:
                              'The saved source information is available, but the live metadata service could not refresh this link right now.',
                          fontSize:
                              12.5,
                          height:
                              1.45,
                          color:
                              colorScheme
                                  .onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  TextButton.icon(
                    onPressed:
                        onRetry,
                    icon: const Icon(
                      Icons
                          .refresh_rounded,
                    ),
                    label:
                        const Text(
                      'Retry live preview',
                    ),
                  ),
                ],
              );
            }

            final metadata =
                snapshot.data ??
                    const SourceMetadata();

            final title =
                metadata.title
                    ?.trim();

            final description =
                metadata.description
                    ?.trim();

            final publisher =
                metadata.publisher
                    ?.trim();

            final author =
                metadata.author
                    ?.trim();

            return Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons
                          .verified_rounded,
                      color:
                          colorScheme
                              .primary,
                    ),
                    const SizedBox(
                      width: 8,
                    ),
                    Expanded(
                      child:
                          CustomText(
                        text: publisher
                                    ?.isNotEmpty ==
                                true
                            ? 'Live metadata from $publisher'
                            : 'Live metadata received',
                        fontSize:
                            12.5,
                        fontWeight:
                            FontWeight
                                .w800,
                      ),
                    ),
                  ],
                ),
                if (title
                        ?.isNotEmpty ==
                    true) ...[
                  const SizedBox(
                    height: 12,
                  ),
                  CustomText(
                    text: title!,
                    fontSize: 14,
                    fontWeight:
                        FontWeight
                            .w800,
                    height: 1.35,
                  ),
                ],
                if (description
                        ?.isNotEmpty ==
                    true) ...[
                  const SizedBox(
                    height: 8,
                  ),
                  CustomText(
                    text:
                        description!,
                    fontSize: 12.5,
                    height: 1.48,
                    color:
                        colorScheme
                            .onSurfaceVariant,
                    maxLines: 4,
                    overflow:
                        TextOverflow
                            .ellipsis,
                  ),
                ],
                if (author
                        ?.isNotEmpty ==
                    true) ...[
                  const SizedBox(
                    height: 9,
                  ),
                  CustomText(
                    text:
                        'Author: $author',
                    fontSize: 11.5,
                    color:
                        colorScheme
                            .onSurfaceVariant,
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Badge
    extends StatelessWidget {
  const _Badge({
    required this.text,
    required this.background,
    required this.foreground,
  });

  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius:
            BorderRadius.circular(
          999,
        ),
      ),
      child: CustomText(
        text: text,
        fontSize: 10.5,
        fontWeight:
            FontWeight.w800,
        color: foreground,
      ),
    );
  }
}