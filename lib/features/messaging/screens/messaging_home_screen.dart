import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/constants/app_setting.dart';
import 'package:reservation_chat_univercity_project/core/utils/navigator.dart';
import 'package:reservation_chat_univercity_project/core/widgets/global_error_section.dart';
import 'package:reservation_chat_univercity_project/core/widgets/global_loading_section.dart';
import 'package:reservation_chat_univercity_project/features/messaging/bloc/chat_bloc.dart';
import 'package:reservation_chat_univercity_project/features/messaging/screens/messaging_chat_screen.dart';
import 'package:reservation_chat_univercity_project/features/messaging/service/models/chat_models.dart';
import 'package:reservation_chat_univercity_project/features/messaging/widgets/chat_conversation_tile.dart';
import 'package:reservation_chat_univercity_project/features/messaging/widgets/messaging_appbar_widget.dart';
import 'package:reservation_chat_univercity_project/features/messaging/widgets/messaging_empty_state.dart';

class MessagingHomeScreen extends StatefulWidget {
  const MessagingHomeScreen({super.key});

  @override
  State<MessagingHomeScreen> createState() => _MessagingHomeScreenState();
}

class _MessagingHomeScreenState extends State<MessagingHomeScreen> {
  final TextEditingController _searchBoxController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String _searchQuery = '';

  String get _myUserId => (currentUserModel.id ?? '').toString();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<ChatBloc>().add(
      const LoadConversationsEvent(page: 1, refresh: true),
    );
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchBoxController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _searchQuery.isNotEmpty) return;
    final position = _scrollController.position;
    if (position.pixels < position.maxScrollExtent - 200) return;

    final bloc = context.read<ChatBloc>();
    final state = bloc.state;
    if (state.hasMoreConversations && !state.isLoadingConversations) {
      bloc.add(LoadConversationsEvent(page: state.currentInboxPage + 1));
    }
  }

  Future<void> _onRefresh() async {
    final bloc = context.read<ChatBloc>();
    bloc.add(const LoadConversationsEvent(page: 1, refresh: true));
    await bloc.stream
        .firstWhere((state) => !state.isLoadingConversations)
        .timeout(const Duration(seconds: 12), onTimeout: () => bloc.state);
  }

  List<ConversationModel> _filterConversations(List<ConversationModel> all) {
    if (_searchQuery.isEmpty) return all;
    final q = _searchQuery.toLowerCase();
    return all.where((conv) {
      final peer = conv.getPeerUser(_myUserId);
      final nameMatch = peer.displayName.toLowerCase().contains(q);
      final msgMatch =
          conv.lastMessage?.inboxPreviewText.toLowerCase().contains(q) ?? false;
      return nameMatch || msgMatch;
    }).toList();
  }

  Future<void> _openConversation(ConversationModel item) async {
    await goScreen(
      context: context,
      screen: MessagingChatScreen(
        conversationId: item.id,
        initialConversation: item,
      ),
    );
    if (mounted) {
      context.read<ChatBloc>().add(
        const LoadConversationsEvent(page: 1, refresh: true),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: BlocBuilder<ChatBloc, ChatState>(
        builder: (context, state) {
          final filteredList = _filterConversations(state.conversations);

          return Column(
            children: [
              MessagingAppbarWidget(
                searchTextEditingController: _searchBoxController,
                appbarTitle: 'messaging.title'.tr(),
                haveFilter: false,
                haveBackButton: false,
                onCloseTapSearch: () {
                  _searchBoxController.clear();
                  setState(() => _searchQuery = '');
                },
                onChangedSearch: (value) {
                  setState(() => _searchQuery = value.trim());
                },
              ),
              if (state.isLoadingConversations && state.conversations.isEmpty)
                Expanded(child: GlobalLoadingSection())
              else if (state.inboxError != null && state.conversations.isEmpty)
                Expanded(
                  child: GlobalErrorSection(
                    message: state.inboxError!,
                    onRetry: () {
                      context.read<ChatBloc>().add(
                        const LoadConversationsEvent(page: 1, refresh: true),
                      );
                    },
                  ),
                )
              else if (filteredList.isEmpty)
                const Expanded(child: MessagingEmptyStateWidget())
              else
                Expanded(
                  child: RefreshIndicator(
                    backgroundColor: cs.primary,
                    color: Colors.white,
                    onRefresh: _onRefresh,
                    child: ListView.separated(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 24.w,
                        vertical: 12.h,
                      ),
                      itemCount: filteredList.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1.h,
                        color: cs.outlineVariant.withValues(alpha: 0.3),
                      ),
                      itemBuilder: (context, index) {
                        final item = filteredList[index];
                        return ChatConversationTile(
                          conversation: item,
                          myUserId: _myUserId,
                          onTap: () => _openConversation(item),
                        );
                      },
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
