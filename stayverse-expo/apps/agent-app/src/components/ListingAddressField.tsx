import { useState } from "react";
import { Modal, View } from "react-native";
import { LocationMapPicker, PlacesAutocompleteField, type StayverseCoords } from "@stayverse/core";
import { Button, Text, TextField } from "@stayverse/ui";

/** A typed address is sufficient; Places search is an optional enhancement. */
export function ListingAddressField({
  address,
  state,
  onStateChange,
  onChange,
}: {
  address: string;
  state: string;
  onStateChange: (state: string) => void;
  onChange: (address: string, placeId: string | null, coords?: StayverseCoords | null) => void;
}) {
  const [search, setSearch] = useState(false);
  const [showMap, setShowMap] = useState(false);
  return (
    <View style={{ gap: 8 }}>
      {search ? (
        <PlacesAutocompleteField
          label="Address"
          value={address}
          onChangeText={(text) => onChange(text, null, null)}
          onSelect={(place) => onChange(place.description, place.placeId, null)}
          placeholder="Search for an address"
        />
      ) : (
        <TextField
          label="Address"
          value={address}
          onChangeText={(text) => onChange(text, null, null)}
          placeholder="Street address, area, city and state"
          multiline
        />
      )}
      <TextField
        label="State"
        value={state}
        onChangeText={onStateChange}
        placeholder="e.g. Lagos or FCT"
      />
      <Text muted>Choose the exact point on the map, then add the state for this listing.</Text>
      <Button
        label={search ? "Enter address manually" : "Search address suggestions"}
        onPress={() => setSearch((value) => !value)}
      />
      <Button label="Pick exact location on map" onPress={() => setShowMap(true)} />
      <Modal visible={showMap} animationType="slide" onRequestClose={() => setShowMap(false)}>
        <LocationMapPicker
          onConfirm={(picked) => {
            onChange(picked.formattedAddress ?? address, picked.placeId, picked.coords);
            setShowMap(false);
          }}
        />
      </Modal>
    </View>
  );
}
