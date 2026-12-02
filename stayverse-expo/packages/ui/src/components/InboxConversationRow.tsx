import { Image, Pressable, StyleSheet, View } from "react-native";
import { Text } from "../theme/Text";
import { useTheme } from "../theme/ThemeProvider";

export type InboxConversationRowProps = {
  name: string;
  preview: string;
  timestamp: string;
  avatarUrl?: string;
  online?: boolean;
  unread?: number;
  outgoing?: boolean;
  onPress: () => void;
};

/** Conversation list layout from the supplied chattype reference. */
export function InboxConversationRow({ name, preview, timestamp, avatarUrl, online, unread = 0, outgoing, onPress }: InboxConversationRowProps) {
  const { colors } = useTheme();
  return (
    <Pressable accessibilityRole="button" accessibilityLabel={`${name}. ${preview}${unread ? `. ${unread} unread messages` : ""}`}
      onPress={onPress} style={({ pressed }) => [styles.row, (unread > 0 || pressed) && styles.highlight]}>
      <View style={styles.avatarWrap}>
        {avatarUrl ? <Image source={{ uri: avatarUrl }} style={styles.avatar} /> :
          <View style={[styles.avatar, styles.initial, { backgroundColor: colors.secondary }]}>
            <Text style={[styles.initialText, { color: colors.foreground }]}>{name.charAt(0).toUpperCase()}</Text>
          </View>}
        {online !== undefined && <View style={[styles.presence, { backgroundColor: online ? "#40B984" : "#BFC1C4", borderColor: colors.background }]} />}
      </View>
      <View style={styles.copy}>
        <Text numberOfLines={1} style={[styles.name, { color: colors.foreground }]}>{name}</Text>
        <Text numberOfLines={1} style={[styles.preview, { color: colors.muted }]}>{outgoing ? "✓ " : ""}{preview}</Text>
      </View>
      <View style={styles.meta}>
        <Text numberOfLines={1} style={[styles.timestamp, { color: colors.muted }]}>{timestamp}</Text>
        {unread > 0 && <View style={styles.badge}><Text style={styles.badgeText}>{unread > 99 ? "99+" : unread}</Text></View>}
      </View>
    </Pressable>
  );
}
const styles = StyleSheet.create({
  row: { minHeight: 82, marginHorizontal: 16, marginVertical: 3, paddingHorizontal: 8, paddingVertical: 12, borderRadius: 12, flexDirection: "row", alignItems: "center", gap: 14 },
  highlight: { backgroundColor: "rgba(251,192,54,0.07)" },
  avatarWrap: { width: 48, height: 48 },
  avatar: { width: 48, height: 48, borderRadius: 24 },
  initial: { alignItems: "center", justifyContent: "center" },
  initialText: { fontSize: 22, fontFamily: "NeueMontreal-Medium" },
  presence: { position: "absolute", right: 0, bottom: 0, width: 12, height: 12, borderRadius: 6, borderWidth: 2 },
  copy: { flex: 1, minWidth: 0, gap: 8 },
  name: { fontSize: 16, lineHeight: 20, fontFamily: "NeueMontreal-Medium" },
  preview: { fontSize: 14, lineHeight: 18 },
  meta: { minWidth: 46, alignItems: "flex-end", alignSelf: "stretch", paddingTop: 2, gap: 9 },
  timestamp: { fontSize: 12, lineHeight: 16 },
  badge: { minWidth: 21, height: 21, paddingHorizontal: 5, borderRadius: 11, backgroundColor: "#FBC036", alignItems: "center", justifyContent: "center" },
  badgeText: { fontSize: 12, lineHeight: 16, color: "#171717" },
});
