import "./globals.css";
import Navbar from "@/components/Navbar";
import Footer from "@/components/Footer";
import FrontendJourneyUiRouteClass from "@/components/FrontendJourneyUiRouteClass";
import ExistingPromptbarDemoMount from "@/components/ExistingPromptbarDemoMount";
import DemoViewRouteClass from "@/components/DemoViewRouteClass";
import DemoViewHtmlStyleCleaner from "@/components/DemoViewHtmlStyleCleaner";
import UnderConstructionNotice from "@/components/UnderConstructionNotice";
import AdminAccessGate from "@/components/AdminAccessGate";
export const metadata = {
  title: "Navaxi",
  description: "Real estate rental website",
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en">
      <body>
        <AdminAccessGate />
        <DemoViewHtmlStyleCleaner />
        <DemoViewRouteClass />
        <ExistingPromptbarDemoMount />
        <FrontendJourneyUiRouteClass />
        <Navbar />
        <div className="pt-20 min-h-screen">
          <UnderConstructionNotice />
          {children}
        </div>
        <Footer />
      </body>
    </html>
  );
}
























