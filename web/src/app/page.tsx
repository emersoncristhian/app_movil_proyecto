import { BannerCarousel } from "@/components/banner-carousel";
import { Brands } from "@/components/brands";
import { Comparison } from "@/components/comparison";
import { Cta } from "@/components/cta";
import { Faq } from "@/components/faq";
import { Features } from "@/components/features";
import { Hero } from "@/components/hero";
import { HowItWorks } from "@/components/how-it-works";
import { ModulesExplorer } from "@/components/modules-explorer";
import { Newsletter } from "@/components/newsletter";
import { Pricing } from "@/components/pricing";
import { Resources } from "@/components/resources";
import { Screens } from "@/components/screens-showcase";
import { SiteFooter } from "@/components/site-footer";
import { SiteHeader } from "@/components/site-header";
import { StatsBand } from "@/components/stats-band";
import { Testimonials } from "@/components/testimonials";

export default function Home() {
  return (
    <>
      <SiteHeader />
      <main>
        <Hero />
        <BannerCarousel />
        <Brands />
        <StatsBand />
        <Features />
        <ModulesExplorer />
        <HowItWorks />
        <Comparison />
        <Screens />
        <Testimonials />
        <Pricing />
        <Resources />
        <Faq />
        <Cta />
        <Newsletter />
      </main>
      <SiteFooter />
    </>
  );
}
