type IconProps = {
  name: string;
  className?: string;
  filled?: boolean;
};

const paths: Record<string, React.ReactNode> = {
  bike: (
    <>
      <circle cx="5.5" cy="17" r="3.5" />
      <circle cx="18.5" cy="17" r="3.5" />
      <path d="M5.5 17 9.5 10.5H14L18.5 17" />
      <path d="M14 10.5 15.5 7.5" />
      <path d="M14.6 7.5H18" />
    </>
  ),
  gauge: (
    <>
      <path d="M3.5 19a8.5 8.5 0 1 1 17 0" />
      <path d="M12 19l4-5.5" />
      <circle cx="12" cy="19" r="1.4" />
    </>
  ),
  bell: (
    <>
      <path d="M6 16v-5a6 6 0 1 1 12 0v5l1.6 2.5H4.4L6 16z" />
      <path d="M10 21a2 2 0 0 0 4 0" />
    </>
  ),
  history: (
    <>
      <path d="M3.5 12a8.5 8.5 0 1 0 2.6-6.1" />
      <path d="M3.5 5.5v4h4" />
      <path d="M12 8.5V12l2.8 1.8" />
    </>
  ),
  pin: (
    <>
      <path d="M12 21s-6-5.2-6-10a6 6 0 1 1 12 0c0 4.8-6 10-6 10z" />
      <circle cx="12" cy="11" r="2.2" />
    </>
  ),
  tag: (
    <>
      <path d="M20.5 13.2 13.2 20.5a1.6 1.6 0 0 1-2.3 0L3.5 13V3.5H13l7.5 7.4a1.6 1.6 0 0 1 0 2.3z" />
      <circle cx="8.2" cy="8.2" r="1.5" />
    </>
  ),
  bolt: <path d="M13 2.5 5 13.5h5.5L9.5 21.5 18.5 10H12z" />,
  arrow: (
    <>
      <path d="M5 12h13" />
      <path d="M12.5 6l6 6-6 6" />
    </>
  ),
  check: <path d="M20 6.5 9.5 17 4 11.5" />,
  checkCircle: (
    <>
      <circle cx="12" cy="12" r="9" />
      <path d="M8.5 12.5l2.2 2.2 4.8-5" />
    </>
  ),
  x: (
    <>
      <path d="M6 6l12 12" />
      <path d="M18 6 6 18" />
    </>
  ),
  plus: (
    <>
      <path d="M12 5v14" />
      <path d="M5 12h14" />
    </>
  ),
  minus: <path d="M5 12h14" />,
  chevron: <path d="M6 9.5l6 6 6-6" />,
  menu: (
    <>
      <path d="M4 7h16" />
      <path d="M4 12h16" />
      <path d="M4 17h16" />
    </>
  ),
  star: (
    <path d="M12 3.6l2.6 5.3 5.9.86-4.27 4.16 1.01 5.88L12 17.02l-5.24 2.78 1.01-5.88L3.5 9.76l5.9-.86z" />
  ),
  shield: (
    <>
      <path d="M12 3l7 3v5.5c0 4.5-3 8.3-7 9.5-4-1.2-7-5-7-9.5V6z" />
      <path d="M9 12l2 2 4-4.5" />
    </>
  ),
  clock: (
    <>
      <circle cx="12" cy="12" r="8.5" />
      <path d="M12 7.5V12l3 1.8" />
    </>
  ),
  users: (
    <>
      <circle cx="9" cy="8" r="3.2" />
      <path d="M3.5 19a5.5 5.5 0 0 1 11 0" />
      <path d="M16 5.2a3.2 3.2 0 0 1 0 6.1" />
      <path d="M17.5 14.2a5.5 5.5 0 0 1 3 4.8" />
    </>
  ),
  cloud: (
    <>
      <path d="M7 18a4 4 0 0 1 0-8 5.5 5.5 0 0 1 10.5 1.6A3.5 3.5 0 0 1 17 18z" />
    </>
  ),
  chart: (
    <>
      <path d="M4 20V4" />
      <path d="M4 20h16" />
      <path d="M8 20v-6" />
      <path d="M12.5 20V9" />
      <path d="M17 20v-9" />
    </>
  ),
  sparkle: (
    <>
      <path d="M12 3v5" />
      <path d="M12 16v5" />
      <path d="M3 12h5" />
      <path d="M16 12h5" />
      <path d="M6 6l3 3" />
      <path d="M15 15l3 3" />
      <path d="M18 6l-3 3" />
      <path d="M9 15l-3 3" />
    </>
  ),
  mail: (
    <>
      <rect x="3" y="5.5" width="18" height="13" rx="3" />
      <path d="M4 7.5l7.3 5.2a1.2 1.2 0 0 0 1.4 0L20 7.5" />
    </>
  ),
  download: (
    <>
      <path d="M12 3.5v11" />
      <path d="M7.5 10.5l4.5 4.5 4.5-4.5" />
      <path d="M4.5 19.5h15" />
    </>
  ),
  wallet: (
    <>
      <rect x="3" y="6" width="18" height="13" rx="3" />
      <path d="M3 10h18" />
      <circle cx="16.5" cy="14.5" r="1.2" />
    </>
  ),
  lock: (
    <>
      <rect x="4.5" y="10.5" width="15" height="9.5" rx="2.5" />
      <path d="M8 10.5V7.8a4 4 0 0 1 8 0v2.7" />
    </>
  ),
  headset: (
    <>
      <path d="M4.5 15v-3a7.5 7.5 0 0 1 15 0v3" />
      <rect x="3" y="14.5" width="4" height="6" rx="1.6" />
      <rect x="17" y="14.5" width="4" height="6" rx="1.6" />
      <path d="M19 20.5a4 4 0 0 1-4 3h-1.5" />
    </>
  ),
  search: (
    <>
      <circle cx="11" cy="11" r="6.5" />
      <path d="M16 16l4.5 4.5" />
    </>
  ),
  settings: (
    <>
      <circle cx="12" cy="12" r="3" />
      <path d="M12 3.5v2M12 18.5v2M4.6 7.7l1.7 1M17.7 15.3l1.7 1M4.6 16.3l1.7-1M17.7 8.7l1.7-1" />
    </>
  ),
  logout: (
    <>
      <path d="M13.5 5.5H6.5a2 2 0 0 0-2 2v9a2 2 0 0 0 2 2h7" />
      <path d="M12 12h9" />
      <path d="M18 8.5l3.5 3.5-3.5 3.5" />
    </>
  ),
  home: (
    <>
      <path d="M4 10.5 12 4l8 6.5" />
      <path d="M6.5 9.5V20h11V9.5" />
    </>
  ),
  filter: (
    <>
      <path d="M4 6h16" />
      <path d="M7 12h10" />
      <path d="M10 18h4" />
    </>
  ),
  dots: (
    <>
      <circle cx="12" cy="5.5" r="1.5" />
      <circle cx="12" cy="12" r="1.5" />
      <circle cx="12" cy="18.5" r="1.5" />
    </>
  ),
};

export function Icon({ name, className, filled }: IconProps) {
  return (
    <svg
      viewBox="0 0 24 24"
      fill={filled ? "currentColor" : "none"}
      stroke={filled ? "none" : "currentColor"}
      strokeWidth={1.8}
      strokeLinecap="round"
      strokeLinejoin="round"
      className={className}
      aria-hidden="true"
    >
      {paths[name] ?? null}
    </svg>
  );
}
