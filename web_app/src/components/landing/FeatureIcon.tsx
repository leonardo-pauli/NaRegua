"use client";

import {
  BellRinging,
  CalendarCheck,
  ChartLineUp,
  ClockCountdown,
  MapPinLine,
  Megaphone,
  Scissors,
  Storefront,
  UsersThree,
  Wallet,
} from "@phosphor-icons/react";
import type { BarberFeatureIconKey, ClientHighlightItem } from "@/data/barber-features";

export function BarberFeatureIcon({
  name,
  size = 22,
  className,
}: {
  name: BarberFeatureIconKey;
  size?: number;
  className?: string;
}) {
  switch (name) {
    case "calendar":
      return <CalendarCheck size={size} weight="duotone" className={className} />;
    case "storefront":
      return <Storefront size={size} weight="duotone" className={className} />;
    case "chart":
      return <ChartLineUp size={size} weight="duotone" className={className} />;
    case "users":
      return <UsersThree size={size} weight="duotone" className={className} />;
    case "scissors":
      return <Scissors size={size} weight="duotone" className={className} />;
    case "megaphone":
      return <Megaphone size={size} weight="duotone" className={className} />;
  }
}

export function ClientHighlightIcon({
  name,
  size = 22,
  className,
}: {
  name: ClientHighlightItem["icon"];
  size?: number;
  className?: string;
}) {
  switch (name) {
    case "map":
      return <MapPinLine size={size} weight="duotone" className={className} />;
    case "clock":
      return <ClockCountdown size={size} weight="duotone" className={className} />;
    case "wallet":
      return <Wallet size={size} weight="duotone" className={className} />;
    case "bell":
      return <BellRinging size={size} weight="duotone" className={className} />;
  }
}
