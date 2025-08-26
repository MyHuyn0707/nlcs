import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:keyboard_dismisser/keyboard_dismisser.dart';
import 'package:medicinal_plants/local_packages/elevarm_ui-0.12.0/lib/elevarm_ui.dart';
import 'package:medicinal_plants/widgets/custom_padding.dart';
import 'package:medicinal_plants/widgets/result.dart';

import '../databases/model/search_history.model.dart';
import '../databases/model/search_result.model.dart';
import '../databases/services/search_history.service.dart';

class Search extends StatefulWidget {
  const Search({super.key, required BuildContext parentContext});

  @override
  State<StatefulWidget> createState() => _Search();
}

class _Search extends State<Search> {
  final _searchHistoryService = SearchHistoryService();

  AnimationController? _snackBarAnimationController;
  final TextEditingController _searchInputController = TextEditingController();
  final List<SearchHistory> _searchHistories = [];
  final List<SearchResult> _searchResults = [];

  @override
  void initState() {
    () async {
      final searchHistories = await _searchHistoryService.getAll();

      setState(() {
        _searchHistories.addAll(searchHistories);
      });
    }.call();

    super.initState();
  }

  @override
  void dispose() {
    _searchInputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardDismisser(
      child: Container(
        child: PagePadding(
          child: Column(
            children: [
              WidgetPadding(
                child: ElevarmTextInputField(
                  prefixIconAssetName: HugeIcons.strokeRoundedSearch01,
                  hintText: 'Sống đời, Me rừng,...',
                  suffixIconAssetName: _searchInputController.text.isNotEmpty
                      ? HugeIcons.strokeRoundedCancel01
                      : null,
                  controller: _searchInputController,
                  onTapSuffix: _searchInputController.text.isNotEmpty
                      ? () {
                          setState(() {
                            _searchInputController.clear();
                            _searchResults.clear();
                          });
                        }
                      : null,
                  errorText: null,
                  enabled: true,
                  onChanged: (value) {
                    setState(() {
                      _searchResults.clear();
                    });
                  },
                ),
              ),
              SizedBox(height: 12),
              WidgetPadding(
                child: SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevarmPrimaryButton.icon(
                    height: 48,
                    text: 'Tìm kiếm',
                    leadingIconAssetName: HugeIcons.strokeRoundedSearch01,
                    trailingIconAssetName: null,
                    onPressed: _searchInputController.text.isNotEmpty
                        ? () {
                            () async {
                              final dio = Dio();
                              final response = await dio.get(
                                'http://localhost:8000/search',
                                queryParameters: {
                                  'q': _searchInputController.text,
                                },
                              );

                              if (response.statusCode == 200) {
                                final data = response.data;

                                final List<SearchResult> results =
                                    (data['results'] as List)
                                        .map(
                                          (item) => SearchResult.fromJson(item),
                                        )
                                        .toList();

                                if (results.isEmpty) {
                                  showElevarmSnackBar(
                                    context: context,
                                    iconAssetName:
                                        HugeIcons.strokeRoundedAlert01,
                                    alignment: Alignment.topRight,
                                    iconColor: ElevarmColors.danger,
                                    title: 'Không tìm thấy',
                                    subtitle:
                                        'Cây thuốc nam không được tìm thấy trong cơ sở dữ liệu.',
                                    duration: Duration(milliseconds: 100),
                                    dismissDuration: Duration(
                                      milliseconds: 100,
                                    ),
                                    reverseDuration: Duration(
                                      milliseconds: 100,
                                    ),
                                    onCloseButton: (animationController) {
                                      animationController?.reverse();
                                    },
                                    onAnimationControllerInit:
                                        (animationController) {
                                          // animationController.duration = Duration(milliseconds: 500);
                                          _snackBarAnimationController =
                                              animationController;
                                          _snackBarAnimationController
                                                  ?.duration =
                                              _snackBarAnimationController
                                                  ?.reverseDuration = Duration(
                                                milliseconds: 400,
                                              );
                                        },
                                  );
                                }

                                setState(() {
                                  _searchResults.addAll(results);
                                });
                              }

                              final result = await _searchHistoryService.insert(
                                SearchHistory(
                                  keyword: _searchInputController.text,
                                  createdDate: DateTime.now(),
                                ),
                              );

                              if (result != 0) {
                                final insertedSearchHistory =
                                    await _searchHistoryService.search(
                                      _searchInputController.text,
                                    );

                                if (insertedSearchHistory.isNotEmpty) {
                                  setState(() {
                                    _searchHistories.insert(
                                      0,
                                      insertedSearchHistory.elementAt(0),
                                    );
                                  });
                                }
                              }
                            }.call();
                          }
                        : null,
                  ),
                ),
              ),
              _searchResults.isNotEmpty
                  ? _searchResultsWidget(context)
                  : _searchHistoriesWidget(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _searchHistoriesWidget(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          WidgetPadding(
            child: ElevarmDivider(
              height: 80,
              thickness: 1,
              color: ElevarmColors.neutral100,
              child: Row(
                spacing: 8,
                children: [
                  Text(
                    'Lịch sử tìm kiếm',
                    style: ElevarmFontFamilies.inter(
                      fontSize: ElevarmFontSizes.xs,
                      fontWeight: ElevarmFontWeights.regular,
                    ),
                  ),
                  if (_searchHistories.isNotEmpty)
                    Container(
                      height: 24,
                      width: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: ElevarmColors.danger400,
                        borderRadius: BorderRadius.circular(
                          ElevarmBorderRadius.xl2,
                        ),
                      ),
                      child: Text(
                        _searchHistories.length.toString(),
                        style: ElevarmFontFamilies.inter(
                          fontSize: ElevarmFontSizes.xs,
                          fontWeight: ElevarmFontWeights.semibold,
                          color: ElevarmColors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _searchHistories.isNotEmpty
                ? Scrollbar(
                    thumbVisibility: true,
                    child: WidgetPadding(
                      child: ListView.separated(
                        physics: BouncingScrollPhysics(),
                        itemBuilder: (BuildContext context, int index) =>
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _searchInputController.text =
                                      _searchHistories[index].keyword;
                                });
                              },
                              child: ElevarmOutlinedCard(
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              _searchHistories[index].keyword,
                                              textAlign: TextAlign.left,
                                              style: ElevarmFontFamilies.inter(
                                                fontSize: ElevarmFontSizes.md,
                                                fontWeight:
                                                    ElevarmFontWeights.bold,
                                              ),
                                            ),
                                            SizedBox(height: 8),
                                            Text(
                                              _searchHistories[index]
                                                  .createdDate
                                                  .toString(),
                                              textAlign: TextAlign.left,
                                              style: ElevarmFontFamilies.inter(
                                                fontSize: ElevarmFontSizes.sm,
                                                fontWeight:
                                                    ElevarmFontWeights.regular,
                                                color: ElevarmColors.neutral300,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const Spacer(),
                                        SizedBox(
                                          height: 40,
                                          width: 40,
                                          child: ElevarmLinkNeutralButton.iconOnly(
                                            iconAssetName:
                                                HugeIcons.strokeRoundedCancel01,
                                            onPressed: () {
                                              () async {
                                                final result =
                                                    await _searchHistoryService
                                                        .delete(
                                                          _searchHistories[index]
                                                                  .id ??
                                                              0,
                                                        );

                                                if (result != 0) {
                                                  setState(() {
                                                    _searchHistories.removeAt(
                                                      index,
                                                    );
                                                  });
                                                }
                                              }.call();
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        separatorBuilder: (BuildContext context, int index) =>
                            SizedBox(height: 12),
                        itemCount: _searchHistories.length,
                      ),
                    ),
                  )
                : Center(
                    child: Text(
                      'Không có lịch sử tìm kiếm',
                      style: ElevarmFontFamilies.inter(
                        fontSize: ElevarmFontSizes.md,
                        fontWeight: ElevarmFontWeights.bold,
                      ),
                    ),
                  ),
          ),
          if (_searchHistories.isNotEmpty)
            WidgetPadding(
              child: Padding(
                padding: const EdgeInsetsGeometry.directional(top: 20),
                child: SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevarmPrimaryButton.icon(
                    text: 'Xóa lịch sử tìm kiếm',
                    leadingIconAssetName: HugeIcons.strokeRoundedDelete01,
                    trailingIconAssetName: null,
                    height: 48,
                    onPressed: () {
                      () async {
                        final result = await _searchHistoryService.clearAll();

                        if (result != 0) {
                          setState(() {
                            _searchHistories.clear();
                          });
                        }
                      }.call();
                    },
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _searchResultsWidget(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          WidgetPadding(
            child: ElevarmDivider(
              height: 80,
              thickness: 1,
              color: ElevarmColors.neutral100,
              child: Row(
                spacing: 8,
                children: [
                  Text(
                    'Kết quả tìm kiếm',
                    style: ElevarmFontFamilies.inter(
                      fontSize: ElevarmFontSizes.xs,
                      fontWeight: ElevarmFontWeights.regular,
                    ),
                  ),
                  if (_searchResults.isNotEmpty)
                    Container(
                      height: 24,
                      width: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: ElevarmColors.danger400,
                        borderRadius: BorderRadius.circular(
                          ElevarmBorderRadius.xl2,
                        ),
                      ),
                      child: Text(
                        _searchResults.length.toString(),
                        style: ElevarmFontFamilies.inter(
                          fontSize: ElevarmFontSizes.xs,
                          fontWeight: ElevarmFontWeights.semibold,
                          color: ElevarmColors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _searchResults.isNotEmpty
                ? Scrollbar(
                    thumbVisibility: true,
                    child: WidgetPadding(
                      child: ListView.separated(
                        physics: BouncingScrollPhysics(),
                        itemBuilder: (BuildContext context, int index) =>
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => Result(
                                      parentContext: context,
                                      searchResult: _searchResults[index],
                                    ),
                                  ),
                                );
                              },
                              child: ElevarmOutlinedCard(
                                child: Row(
                                  spacing: 12,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 1,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          ElevarmBorderRadius.sm,
                                        ),
                                        child: Image.network(
                                          'http://localhost:3000/uploads/${_searchResults[index].image}',
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _searchResults[index].name,
                                            textAlign: TextAlign.left,
                                            style: ElevarmFontFamilies.inter(
                                              fontSize: ElevarmFontSizes.md,
                                              fontWeight:
                                                  ElevarmFontWeights.bold,
                                            ),
                                          ),
                                          SizedBox(height: 8),
                                          Text(
                                            _searchResults[index].description
                                                .replaceAll(r'\r\n', '\n'),
                                            textAlign: TextAlign.left,
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 5,
                                            style: ElevarmFontFamilies.inter(
                                              fontSize: ElevarmFontSizes.sm,
                                              fontWeight:
                                                  ElevarmFontWeights.regular,
                                              color: ElevarmColors.neutral300,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        separatorBuilder: (BuildContext context, int index) =>
                            SizedBox(height: 12),
                        itemCount: _searchResults.length,
                      ),
                    ),
                  )
                : Center(
                    child: Text(
                      'Không được tìm thấy trong cơ sở dữ liệu',
                      style: ElevarmFontFamilies.inter(
                        fontSize: ElevarmFontSizes.md,
                        fontWeight: ElevarmFontWeights.bold,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
