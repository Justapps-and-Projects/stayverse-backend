import { StyleSheet, View } from "react-native";
import { Image } from "expo-image";
import { brandSplashGif, brandSplashPoster } from "@stayverse/assets";
import { useReducedBrandMotion } from "./useReducedBrandMotion";

/** Original supplied animation, on the same black field as the native launch screen. */
export function BrandSplash() {
  const reducedMotion = useReducedBrandMotion();
  return (
    <View style={styles.root} accessibilityLabel="StayVerse is starting">
      <Image
        source={reducedMotion ? brandSplashPoster : brandSplashGif}
        style={styles.image}
        contentFit="contain"
        autoplay={!reducedMotion}
        accessibilityLabel="StayVerse"
      />
    </View>
  );
}
const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: "#000000", alignItems: "center", justifyContent: "center" },
  image: { width: 300, height: 300, maxWidth: "100%" },
});
