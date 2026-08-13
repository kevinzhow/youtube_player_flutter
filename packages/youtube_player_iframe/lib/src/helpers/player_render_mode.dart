bool shouldUseYoutubePlayerMobileOverlay({
  required bool isMobile,
  required bool useInlinePlayerOnMobile,
}) {
  return isMobile && !useInlinePlayerOnMobile;
}
