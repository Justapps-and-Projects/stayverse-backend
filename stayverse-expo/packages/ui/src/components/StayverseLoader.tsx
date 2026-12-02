import { StyleSheet, View, type StyleProp, type ViewStyle } from "react-native";
import { Image } from "expo-image";
import { brandLoaderLargeGif, brandLoaderSmallGif, brandLoaderPoster } from "@stayverse/assets";
import { useReducedBrandMotion } from "./useReducedBrandMotion";

export type StayverseLoaderProps = {
  /** Retained for existing callers; the supplied gold artwork keeps its original colors. */
  color?: string;
  size?: number;
  style?: StyleProp<ViewStyle>;
};
export function StayverseLoader({ size = 64, style }: StayverseLoaderProps) {
  const reducedMotion = useReducedBrandMotion();
  return (
    <View accessibilityRole="progressbar" accessibilityLabel="Loading" style={[styles.wrap, style]}>
      <Image source={reducedMotion ? brandLoaderPoster : size > 64 ? brandLoaderLargeGif : brandLoaderSmallGif}
        contentFit="contain" autoplay={!reducedMotion}
        style={{ width: size, height: size, borderRadius: Math.min(16, size / 4), backgroundColor: "#000000" }} />
    </View>
  );
}
const styles = StyleSheet.create({ wrap: { alignItems: "center", justifyContent: "center" } });
