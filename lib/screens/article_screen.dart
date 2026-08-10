import 'package:flutter/material.dart';

import '../models/article_model.dart';
import '../services/article_service.dart';
import '../widgets/custom_text.dart';
import 'article_detail_screen.dart';

class ArticleScreen extends StatefulWidget {
  const ArticleScreen({super.key});

  @override
  State<ArticleScreen> createState() =>
      _ArticleScreenState();
}

class _ArticleScreenState extends State<ArticleScreen>
    with AutomaticKeepAliveClientMixin<ArticleScreen> {
  final ArticleService _service = ArticleService();

  final TextEditingController _searchController =
      TextEditingController();

  late Future<List<Article>> _futureArticles;

  String _query = '';
  String _category = 'All';

  static const List<String> _categories = [
    'All',
    'Governance',
    'Technology & Society',
    'Poverty',
    'Agriculture',
  ];

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    _futureArticles =
        _service.getAllArticles();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _service.dispose();

    super.dispose();
  }

  void _openArticle(
    Article article,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) {
          return ArticleDetailScreen(
            article: article,
          );
        },
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    super.build(context);

    final colorScheme =
        Theme.of(context).colorScheme;

    return FutureBuilder<List<Article>>(
      future: _futureArticles,
      builder: (
        context,
        snapshot,
      ) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child:
                CircularProgressIndicator.adaptive(),
          );
        }

        if (snapshot.hasError) {
          return _ErrorState(
            message:
                snapshot.error.toString(),
            onRetry: () {
              setState(() {
                _futureArticles =
                    _service.getAllArticles();
              });
            },
          );
        }

        final articles =
            snapshot.data ??
                const <Article>[];

        final normalizedQuery =
            _query.trim().toLowerCase();

        final filtered =
            articles.where(
          (article) {
            final categoryMatches =
                _category == 'All' ||
                    article.category ==
                        _category;

            final queryMatches =
                normalizedQuery.isEmpty ||
                    article.title
                        .toLowerCase()
                        .contains(
                          normalizedQuery,
                        ) ||
                    article.summary
                        .toLowerCase()
                        .contains(
                          normalizedQuery,
                        ) ||
                    article.source
                        .toLowerCase()
                        .contains(
                          normalizedQuery,
                        ) ||
                    article.category
                        .toLowerCase()
                        .contains(
                          normalizedQuery,
                        );

            return categoryMatches &&
                queryMatches;
          },
        ).toList(
          growable: false,
        );

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.fromLTRB(
                  18,
                  4,
                  18,
                  14,
                ),
                child: _HeroHeader(
                  articleCount:
                      articles.length,
                ),
              ),
            ),

            // Search bar
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 18,
                ),
                child: TextField(
                  controller:
                      _searchController,
                  textInputAction:
                      TextInputAction.search,
                  onChanged: (value) {
                    setState(() {
                      _query = value;
                    });
                  },
                  decoration:
                      InputDecoration(
                    hintText:
                        'Search title, source, or topic...',
                    prefixIcon:
                        const Icon(
                      Icons.search_rounded,
                    ),
                    suffixIcon:
                        _query.isEmpty
                            ? null
                            : IconButton(
                                tooltip:
                                    'Clear search',
                                onPressed:
                                    () {
                                  _searchController
                                      .clear();

                                  setState(
                                    () {
                                      _query =
                                          '';
                                    },
                                  );
                                },
                                icon:
                                    const Icon(
                                  Icons
                                      .close_rounded,
                                ),
                              ),
                  ),
                ),
              ),
            ),

            // Category filters
            SliverToBoxAdapter(
              child: SizedBox(
                height: 62,
                child:
                    ListView.separated(
                  scrollDirection:
                      Axis.horizontal,
                  padding:
                      const EdgeInsets
                          .fromLTRB(
                    18,
                    12,
                    18,
                    8,
                  ),
                  itemCount:
                      _categories.length,
                  separatorBuilder:
                      (
                    context,
                    index,
                  ) {
                    return const SizedBox(
                      width: 8,
                    );
                  },
                  itemBuilder:
                      (
                    context,
                    index,
                  ) {
                    final category =
                        _categories[
                            index];

                    return ChoiceChip(
                      label:
                          Text(category),
                      selected:
                          _category ==
                              category,
                      onSelected:
                          (selected) {
                        setState(() {
                          _category =
                              category;
                        });
                      },
                    );
                  },
                ),
              ),
            ),

            if (filtered.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyState(
                  hasQuery:
                      normalizedQuery
                              .isNotEmpty ||
                          _category !=
                              'All',
                ),
              )
            else
              SliverPadding(
                padding:
                    const EdgeInsets
                        .fromLTRB(
                  18,
                  4,
                  18,
                  28,
                ),
                sliver:
                    SliverList.separated(
                  itemCount:
                      filtered.length,
                  separatorBuilder:
                      (
                    context,
                    index,
                  ) {
                    return const SizedBox(
                      height: 14,
                    );
                  },
                  itemBuilder:
                      (
                    context,
                    index,
                  ) {
                    final article =
                        filtered[index];

                    return _ArticleCard(
                      article:
                          article,
                      colorScheme:
                          colorScheme,
                      onTap: () {
                        _openArticle(
                          article,
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class _HeroHeader
    extends StatelessWidget {
  const _HeroHeader({
    required this.articleCount,
  });

  final int articleCount;

  @override
  Widget build(
    BuildContext context,
  ) {
    final colorScheme =
        Theme.of(context).colorScheme;

    return Container(
      padding:
          const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius:
            BorderRadius.circular(24),
        gradient: LinearGradient(
          begin:
              Alignment.topLeft,
          end:
              Alignment.bottomRight,
          colors: [
            colorScheme.primary,
            colorScheme.tertiary,
          ],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                const CustomText(
                  text:
                      'PH Issues Reader',
                  fontSize: 23,
                  fontWeight:
                      FontWeight.w800,
                  color: Colors.white,
                ),
                const SizedBox(
                  height: 7,
                ),
                CustomText(
                  text:
                      '$articleCount curated sources on governance, poverty, technology, and agriculture.',
                  fontSize: 13,
                  color: Colors.white
                      .withValues(
                    alpha: 0.86,
                  ),
                  height: 1.45,
                ),
              ],
            ),
          ),
          const SizedBox(
            width: 14,
          ),
          Container(
            width: 58,
            height: 58,
            decoration:
                BoxDecoration(
              color: Colors.white
                  .withValues(
                alpha: 0.14,
              ),
              shape:
                  BoxShape.circle,
              border:
                  Border.all(
                color: Colors.white
                    .withValues(
                  alpha: 0.24,
                ),
              ),
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArticleCard
    extends StatelessWidget {
  const _ArticleCard({
    required this.article,
    required this.colorScheme,
    required this.onTap,
  });

  final Article article;
  final ColorScheme colorScheme;
  final VoidCallback onTap;

  @override
  Widget build(
    BuildContext context,
  ) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            // Article photo
            _ArticleArtwork(
              article: article,
            ),

            Padding(
              padding:
                  const EdgeInsets.all(
                16,
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _SmallBadge(
                        text:
                            article.kindLabel,
                        background:
                            colorScheme
                                .secondaryContainer,
                        foreground:
                            colorScheme
                                .onSecondaryContainer,
                      ),
                      _SmallBadge(
                        text:
                            article.category,
                        background:
                            colorScheme
                                .surfaceContainerHighest,
                        foreground:
                            colorScheme
                                .onSurfaceVariant,
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  CustomText(
                    text:
                        article.title,
                    fontSize: 17,
                    fontWeight:
                        FontWeight.w800,
                    maxLines: 3,
                    overflow:
                        TextOverflow
                            .ellipsis,
                    height: 1.25,
                  ),
                  const SizedBox(
                    height: 8,
                  ),
                  CustomText(
                    text:
                        article.summary,
                    fontSize: 12.5,
                    maxLines: 3,
                    overflow:
                        TextOverflow
                            .ellipsis,
                    height: 1.45,
                    color:
                        colorScheme
                            .onSurfaceVariant,
                  ),
                  const SizedBox(
                    height: 14,
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons
                            .public_rounded,
                        size: 16,
                        color:
                            colorScheme
                                .primary,
                      ),
                      const SizedBox(
                        width: 6,
                      ),
                      Expanded(
                        child:
                            CustomText(
                          text:
                              article
                                  .source,
                          fontSize:
                              11.5,
                          fontWeight:
                              FontWeight
                                  .w700,
                          color:
                              colorScheme
                                  .onSurfaceVariant,
                          maxLines: 1,
                          overflow:
                              TextOverflow
                                  .ellipsis,
                        ),
                      ),
                      const SizedBox(
                        width: 8,
                      ),
                      Icon(
                        Icons
                            .arrow_forward_ios_rounded,
                        size: 13,
                        color:
                            colorScheme
                                .onSurfaceVariant,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArticleArtwork
    extends StatelessWidget {
  const _ArticleArtwork({
    required this.article,
  });

  final Article article;

  @override
  Widget build(
    BuildContext context,
  ) {
    final colorScheme =
        Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      height: 190,
      child: Stack(
        fit: StackFit.expand,
        children: [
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
                    colorScheme
                        .primaryContainer,
                alignment:
                    Alignment.center,
                child: Icon(
                  Icons
                      .image_not_supported_outlined,
                  size: 48,
                  color:
                      colorScheme
                          .onPrimaryContainer,
                ),
              );
            },
          ),

          // Small gradient improves
          // visibility of source label.
          const DecoratedBox(
            decoration:
                BoxDecoration(
              gradient:
                  LinearGradient(
                begin:
                    Alignment.topCenter,
                end:
                    Alignment
                        .bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black45,
                ],
              ),
            ),
          ),

          Positioned(
            left: 12,
            bottom: 12,
            child: Container(
              padding:
                  const EdgeInsets
                      .symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration:
                  BoxDecoration(
                color: Colors.black
                    .withValues(
                  alpha: 0.58,
                ),
                borderRadius:
                    BorderRadius
                        .circular(
                  999,
                ),
              ),
              child: CustomText(
                text:
                    article.source,
                fontSize: 10.5,
                fontWeight:
                    FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),

          Positioned(
            right: 12,
            bottom: 12,
            child: Container(
              padding:
                  const EdgeInsets
                      .symmetric(
                horizontal: 9,
                vertical: 5,
              ),
              decoration:
                  BoxDecoration(
                color: Colors.black
                    .withValues(
                  alpha: 0.58,
                ),
                borderRadius:
                    BorderRadius
                        .circular(
                  999,
                ),
              ),
              child: CustomText(
                text:
                    '#${article.id}',
                fontSize: 10,
                fontWeight:
                    FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallBadge
    extends StatelessWidget {
  const _SmallBadge({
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
        horizontal: 8,
        vertical: 4,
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
        fontSize: 9.5,
        fontWeight:
            FontWeight.w800,
        color: foreground,
      ),
    );
  }
}

class _EmptyState
    extends StatelessWidget {
  const _EmptyState({
    required this.hasQuery,
  });

  final bool hasQuery;

  @override
  Widget build(
    BuildContext context,
  ) {
    final colorScheme =
        Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(30),
        child: Column(
          mainAxisSize:
              MainAxisSize.min,
          children: [
            Icon(
              hasQuery
                  ? Icons
                      .search_off_rounded
                  : Icons
                      .inbox_outlined,
              size: 54,
              color:
                  colorScheme.primary,
            ),
            const SizedBox(
              height: 14,
            ),
            CustomText(
              text: hasQuery
                  ? 'No sources match your search or filter.'
                  : 'No sources are available.',
              fontSize: 15,
              fontWeight:
                  FontWeight.w700,
              textAlign:
                  TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState
    extends StatelessWidget {
  const _ErrorState({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(
    BuildContext context,
  ) {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(28),
        child: Column(
          mainAxisSize:
              MainAxisSize.min,
          children: [
            const Icon(
              Icons
                  .error_outline_rounded,
              size: 52,
            ),
            const SizedBox(
              height: 14,
            ),
            const CustomText(
              text:
                  'Could not load the curated source list.',
              fontSize: 16,
              fontWeight:
                  FontWeight.w700,
              textAlign:
                  TextAlign.center,
            ),
            const SizedBox(
              height: 8,
            ),
            CustomText(
              text: message,
              fontSize: 12,
              textAlign:
                  TextAlign.center,
            ),
            const SizedBox(
              height: 16,
            ),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(
                Icons.refresh_rounded,
              ),
              label:
                  const Text(
                'Try again',
              ),
            ),
          ],
        ),
      ),
    );
  }
}