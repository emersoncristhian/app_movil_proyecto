type PhoneFrameProps = {
  src?: string;
  alt?: string;
  className?: string;
  children?: React.ReactNode;
};

export function PhoneFrame({
  src,
  alt = "",
  className = "",
  children,
}: PhoneFrameProps) {
  return (
    <div
      className={`glow-soft relative rounded-[2.5rem] border border-line bg-base p-2 ${className}`}
    >
      <div className="relative aspect-[390/844] overflow-hidden rounded-[2rem] border border-line-2 bg-base">
        {children ??
          (src && (
            // eslint-disable-next-line @next/next/no-img-element
            <img
              src={src}
              alt={alt}
              width={390}
              height={844}
              loading="lazy"
              className="absolute inset-0 h-full w-full object-cover"
            />
          ))}
      </div>
    </div>
  );
}
