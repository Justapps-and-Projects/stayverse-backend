import React from "react";
import { fireEvent, render, screen } from "@testing-library/react-native";
import { InboxConversationRow } from "./InboxConversationRow";
import { ThemeProvider } from "../theme/ThemeProvider";

it("opens the conversation and announces its unread count", async () => {
  const open = jest.fn();
  await render(<ThemeProvider><InboxConversationRow name="Darlene Steward" preview="Please take a look at the images." timestamp="18:31" unread={3} onPress={open} /></ThemeProvider>);
  expect(screen.getByText("18:31")).toBeTruthy();
  expect(screen.getByText("3")).toBeTruthy();
  await fireEvent.press(screen.getByRole("button", { name: /Darlene Steward.*3 unread messages/ }));
  expect(open).toHaveBeenCalledTimes(1);
});
it("keeps read conversations free of unread badges", async () => {
  await render(<ThemeProvider><InboxConversationRow name="Lee Williamson" preview="See you soon" timestamp="Yesterday" unread={0} onPress={() => {}} /></ThemeProvider>);
  expect(screen.queryByText("0")).toBeNull();
  expect(screen.getByText("See you soon")).toBeTruthy();
});
