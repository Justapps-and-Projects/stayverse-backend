import { useCallback, useMemo } from "react";
import { StyleSheet, View } from "react-native";
import { router, type Href } from "expo-router";
import { ChannelList, WithComponents } from "stream-chat-expo";
import type { Channel } from "stream-chat";
import {
  getStreamUserId,
  useAuthStore,
  useStreamUiStore,
} from "@stayverse/core";
import { EmptyState, InboxConversationRow, LoadingSpinner, Text, spacing, useTheme } from "@stayverse/ui";

function InboxEmpty() {
  return (
    <EmptyState
      title="No conversations yet"
      description="Message an agent from a listing to start chatting."
    />
  );
}

function InboxPreview({ channel, unread = 0, lastMessage }: { channel: Channel; unread?: number; lastMessage?: unknown }) {
  const currentId = channel.getClient().userID;
  const peers = Object.values(channel.state.members).map(member => member.user).filter(user => user && user.id !== currentId);
  const peer = peers[0];
  const data = channel.data as Record<string, unknown> | undefined;
  const message = lastMessage as { text?: string; created_at?: string | Date; user?: { id?: string }; attachments?: unknown[] } | undefined;
  const name = String(data?.name || peers.map(user => user?.name || user?.id).join(", ") || "Conversation");
  const avatar = data?.image || peer?.image;
  const date = message?.created_at ? new Date(message.created_at) : null;
  const today = new Date();
  const yesterday = new Date(); yesterday.setDate(today.getDate() - 1);
  const timestamp = !date || Number.isNaN(date.getTime()) ? "" : date.toDateString() === today.toDateString()
    ? date.toLocaleTimeString([], { hour: "2-digit", minute: "2-digit", hour12: false })
    : date.toDateString() === yesterday.toDateString() ? "Yesterday" : date.toLocaleDateString([], { day: "numeric", month: "short" });
  return <InboxConversationRow name={name} avatarUrl={typeof avatar === "string" ? avatar : undefined}
    preview={message?.text || (message?.attachments?.length ? "Sent an attachment" : "Start a conversation")}
    timestamp={timestamp} unread={unread} online={peers.length === 1 ? peer?.online : undefined}
    outgoing={!!currentId && message?.user?.id === currentId}
    onPress={() => router.push(`/chat/${encodeURIComponent(channel.cid)}` as Href)} />;
}

export function InboxChannelList() {
  const { colors } = useTheme();
  const user = useAuthStore((s) => s.user);
  const ready = useStreamUiStore((s) => s.ready);
  const streamUserId = getStreamUserId(user);

  const filters = useMemo(
    () =>
      streamUserId
        ? {
            type: "messaging",
            members: { $in: [streamUserId] },
          }
        : undefined,
    [streamUserId],
  );

  const sort = useMemo(() => [{ last_message_at: -1 as const }], []);
  const options = useMemo(() => ({ state: true, watch: true, limit: 20 }), []);

  const onSelect = useCallback((channel: Channel) => {
    router.push(`/chat/${encodeURIComponent(channel.cid)}` as Href);
  }, []);

  if (!streamUserId) {
    return (
      <View style={[styles.flex, { backgroundColor: colors.background }]}>
        <EmptyState title="Sign in to view messages" />
      </View>
    );
  }

  if (!ready || !filters) {
    return (
      <View style={[styles.flex, styles.pad, { backgroundColor: colors.background }]}>
        <LoadingSpinner />
        <Text variant="body" muted>
          Connecting to inbox…
        </Text>
      </View>
    );
  }

  return (
    <View style={[styles.flex, { backgroundColor: colors.background }]}>
      <WithComponents overrides={{ EmptyStateIndicator: InboxEmpty, ChannelPreview: InboxPreview }}>
        <ChannelList
          filters={filters}
          sort={sort}
          options={options}
          onSelect={onSelect}
        />
      </WithComponents>
    </View>
  );
}

const styles = StyleSheet.create({
  flex: { flex: 1 },
  pad: { padding: spacing.lg, justifyContent: "center" },
});
