import * as ImagePicker from "expo-image-picker";
import { VideoView, useVideoPlayer } from "expo-video";
import { ListingAddressField } from "../../src/components/ListingAddressField";
import { useMemo, useState } from "react";
import {
  Image,
  Pressable,
  ScrollView,
  StyleSheet,
  View,
} from "react-native";
import { Stack, router } from "expo-router";
import {
  pickListingImages,
  useCreateApartmentListingMutation,
  type PickedImage,
} from "@stayverse/core";
import {
  Button,
  Text,
  TextField,
  showToast,
  spacing,
  useTheme,
} from "@stayverse/ui";

const AMENITIES = [
  "Indoor Chef",
  "Lift",
  "Swimming Pool",
  "Balcony",
  "Snooker Board",
  "Garage",
  "Security",
  "Gym",
  "Air Conditioning",
  "Parking",
  "Wifi",
  "Washer",
] as const;

const TYPES = ["Studio", "Apartment", "Duplex", "Penthouse"] as const;
const TIME_PATTERN = /^([01]\d|2[0-3]):[0-5]\d$/;

/** Flutter apartment New Advert — condensed single-screen create. */
export default function CreateApartmentScreen() {
  const { colors } = useTheme();
  const mutation = useCreateApartmentListingMutation();

  const [name, setName] = useState("");
  const [details, setDetails] = useState("");
  const [address, setAddress] = useState("");
  const [placeId, setPlaceId] = useState<string | null>(null);
  const [state, setState] = useState("");
  const [location, setLocation] = useState<{ latitude: number; longitude: number } | null>(null);
  const [apartmentType, setApartmentType] = useState<string>("Apartment");
  const [bedrooms, setBedrooms] = useState("1");
  const [guests, setGuests] = useState("2");
  const [price, setPrice] = useState("");
  const [caution, setCaution] = useState("0");
  const [rules, setRules] = useState("");
  const [checkIn, setCheckIn] = useState("09:00");
  const [checkOut, setCheckOut] = useState("12:00");
  const [amenities, setAmenities] = useState<string[]>([]);
  const [video, setVideo] = useState<ImagePicker.ImagePickerAsset | null>(null);
  const [pickingVideo, setPickingVideo] = useState(false);
  const [images, setImages] = useState<PickedImage[]>([]);

  const canSubmit = useMemo(() => {
    return (
      name.trim().length > 0 &&
      details.trim().length > 0 &&
      address.trim().length > 0 &&
      state.trim().length > 0 &&
      amenities.length >= 3 &&
      Number(price) > 0 &&
      TIME_PATTERN.test(checkIn.trim()) &&
      (!checkOut.trim() || TIME_PATTERN.test(checkOut.trim())) &&
      images.length >= 2
    );
  }, [address, amenities.length, checkIn, checkOut, details, images.length, name, price, state]);

  const toggleAmenity = (item: string) => {
    setAmenities((prev) =>
      prev.includes(item) ? prev.filter((a) => a !== item) : [...prev, item],
    );
  };

  const pickImages = async () => {
    const picked = await pickListingImages({ selectionLimit: 12 });
    if (picked.length) setImages((prev) => [...prev, ...picked].slice(0, 12));
  };

  const pickVideo = async () => {
    setPickingVideo(true);
    try {
      const result = await ImagePicker.launchImageLibraryAsync({ mediaTypes: ["videos"], allowsMultipleSelection: false });
      if (result.canceled) return;
      const asset = result.assets[0];
      if (!asset || !asset.duration || asset.duration > 42000 || (asset.fileSize ?? 0) > 50 * 1024 * 1024) {
        throw new Error("Choose a video up to 42 seconds and 50 MB.");
      }
      setVideo(asset);
    } catch (error) {
      showToast({ type: "error", title: error instanceof Error ? error.message : "Could not select video" });
    } finally {
      setPickingVideo(false);
    }
  };

  const submit = async () => {
    if (!canSubmit) {
      showToast({
        type: "error",
        title: "Add name, details, address, 3 amenities, valid times, price, and at least 2 photos",
      });
      return;
    }
    try {
      await mutation.mutateAsync({
        apartmentName: name.trim(),
        details: details.trim(),
        address: address.trim(),
        placeId,
        state: state.trim(),
        latitude: location?.latitude,
        longitude: location?.longitude,
        apartmentType,
        numberOfBedrooms: Number(bedrooms) || 1,
        amenities,
        pricePerDay: Number(price) || 0,
        cautionFee: Number(caution) || 0,
        houseRules: rules.trim() || undefined,
        maxGuests: Number(guests) || 1,
        checkIn: new Date(`2000-01-01T${checkIn}:00.000Z`).toISOString(),
        checkOut: checkOut.trim()
          ? new Date(`2000-01-01T${checkOut}:00.000Z`).toISOString()
          : undefined,
        images,
        video: video ? { uri: video.uri, mimeType: video.mimeType ?? "video/mp4", fileName: video.fileName ?? "apartment.mp4" } : undefined,
      });
      showToast({ type: "success", title: "Apartment submitted for review" });
      router.back();
    } catch (e) {
      showToast({
        type: "error",
        title: e instanceof Error ? e.message : "Please Try Again",
      });
    }
  };

  return (
    <View style={[styles.flex, { backgroundColor: colors.background }]}>
      <Stack.Screen options={{ title: "New Advert" }} />
      <ScrollView
        contentContainerStyle={styles.content}
        keyboardShouldPersistTaps="handled"
      >
        <Text muted>Please fill in this form to make a post</Text>

        <TextField
          label="Apartment name"
          value={name}
          onChangeText={setName}
          placeholder="e.g. Lekki Studio"
        />
        <TextField
          label="Details"
          value={details}
          onChangeText={setDetails}
          placeholder="Describe the space"
          multiline
          style={{ minHeight: 80, textAlignVertical: "top" }}
        />

        <ListingAddressField
          address={address}
          state={state}
          onStateChange={setState}
          onChange={(text, selectedPlaceId, coords) => {
            setAddress(text);
            setPlaceId(selectedPlaceId);
            setLocation(coords ?? null);
          }}
        />

        <Text style={[styles.label, { color: colors.foreground }]}>Type</Text>
        <View style={styles.chips}>
          {TYPES.map((t) => (
            <Pressable
              key={t}
              onPress={() => setApartmentType(t)}
              style={[
                styles.chip,
                {
                  backgroundColor:
                    apartmentType === t ? colors.primary : colors.secondary,
                },
              ]}
            >
                <Text style={{ color: apartmentType === t ? "#0C0C0C" : colors.foreground }}>{t}</Text>
            </Pressable>
          ))}
        </View>

        <View style={styles.row}>
          <TextField
            label="Bedrooms"
            value={bedrooms}
            onChangeText={setBedrooms}
            keyboardType="number-pad"
            containerStyle={styles.half}
          />
          <TextField
            label="Max guests"
            value={guests}
            onChangeText={setGuests}
            keyboardType="number-pad"
            containerStyle={styles.half}
          />
        </View>

        <View style={styles.row}>
          <TextField
            label="Price / day"
            value={price}
            onChangeText={setPrice}
            keyboardType="decimal-pad"
            prefix={<Text>₦</Text>}
            containerStyle={styles.half}
          />
          <TextField
            label="Caution fee"
            value={caution}
            onChangeText={setCaution}
            keyboardType="decimal-pad"
            prefix={<Text>₦</Text>}
            containerStyle={styles.half}
          />
        </View>

        <TextField
          label="House rules"
          value={rules}
          onChangeText={setRules}
          placeholder="Optional"
          multiline
        />

        <View style={styles.row}>
          <TextField
            label="Check-in time"
            value={checkIn}
            onChangeText={setCheckIn}
            placeholder="09:00"
            containerStyle={styles.half}
          />
          <TextField
            label="Check-out time"
            value={checkOut}
            onChangeText={setCheckOut}
            placeholder="12:00"
            containerStyle={styles.half}
          />
        </View>

        <Text style={[styles.label, { color: colors.foreground }]}>Amenities</Text>
        <View style={styles.chips}>
          {AMENITIES.map((a) => {
            const selected = amenities.includes(a);
            return (
              <Pressable
                key={a}
                onPress={() => toggleAmenity(a)}
                style={[
                  styles.chip,
                  {
                    backgroundColor: selected
                      ? colors.primary
                      : colors.secondary,
                  },
                ]}
              >
                <Text style={{ color: selected ? "#0C0C0C" : colors.foreground }}>{a}</Text>
              </Pressable>
            );
          })}
        </View>

        <Text style={[styles.label, { color: colors.foreground }]}>
          Photos (min 2)
        </Text>
        <View style={styles.imagesRow}>
          {images.map((img) => (
            <Image key={img.uri} source={{ uri: img.uri }} style={styles.thumb} />
          ))}
          <Pressable
            onPress={() => void pickImages()}
            style={[styles.addPhoto, { borderColor: colors.border }]}
          >
            <Text style={{ color: colors.muted }}>+ Add</Text>
          </Pressable>
        </View>

        <Text style={styles.label}>Apartment video (optional)</Text>
        <Text muted>One video, up to 42 seconds and 50 MB. MP4 or MOV.</Text>
        {video && <ApartmentVideoPreview uri={video.uri} />}
        <Button label={video ? "Replace video" : "Add video"} onPress={() => void pickVideo()} loading={pickingVideo} disabled={mutation.isPending} />
        {video && <Button label="Remove video" onPress={() => setVideo(null)} disabled={mutation.isPending} />}

        <Button
          label="Submit"
          variant="dark"
          onPress={() => void submit()}
          loading={mutation.isPending}
          disabled={!canSubmit || pickingVideo}
        />
      </ScrollView>
    </View>
  );
}

function ApartmentVideoPreview({ uri }: { uri: string }) {
  const player = useVideoPlayer(uri);
  return <VideoView player={player} style={{ width: "100%", height: 220, borderRadius: 16 }} nativeControls contentFit="contain" />;
}

const styles = StyleSheet.create({
  flex: { flex: 1 },
  content: {
    padding: spacing.lg,
    gap: spacing.md,
    paddingBottom: spacing.xl,
  },
  label: { fontSize: 14, fontWeight: "600" },
  chips: { flexDirection: "row", flexWrap: "wrap", gap: 8 },
  chip: {
    paddingHorizontal: 12,
    paddingVertical: 8,
    borderRadius: 8,
  },
  row: { flexDirection: "row", gap: spacing.sm },
  half: { flex: 1 },
  imagesRow: { flexDirection: "row", flexWrap: "wrap", gap: 8 },
  thumb: { width: 72, height: 72, borderRadius: 8 },
  addPhoto: {
    width: 72,
    height: 72,
    borderRadius: 8,
    borderWidth: 1,
    alignItems: "center",
    justifyContent: "center",
  },
});
