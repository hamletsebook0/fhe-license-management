"use client";

import { WalletConnect } from "@/components/wallet-connect";
import { HeroSection } from "@/components/hero-section";
import { LicenseForm } from "@/components/license-form";
import { ComplianceDashboard } from "@/components/compliance-dashboard";
import { Toaster } from "@/components/ui/toaster";
import { motion } from "framer-motion";
import { ShieldCheck } from "lucide-react";

export default function Home() {
  return (
    <div className="min-h-screen flex flex-col">
      {/* Header */}
      <header className="sticky top-0 z-50 w-full border-b glass-effect">
        <div className="container mx-auto flex h-16 items-center justify-between px-4 sm:px-8 max-w-7xl">
          <motion.div
            initial={{ opacity: 0, x: -20 }}
            animate={{ opacity: 1, x: 0 }}
            className="flex items-center gap-2"
          >
            <ShieldCheck className="w-8 h-8 text-primary" />
            <span className="text-xl font-bold gradient-text">
              FHE License Manager
            </span>
          </motion.div>

          <motion.div
            initial={{ opacity: 0, x: 20 }}
            animate={{ opacity: 1, x: 0 }}
          >
            <WalletConnect />
          </motion.div>
        </div>
      </header>

      {/* Main Content */}
      <main className="flex-1 container mx-auto px-4 sm:px-8 max-w-7xl">
        <HeroSection />

        {/* Dashboard Section */}
        <section className="py-12">
          <ComplianceDashboard />
        </section>

        {/* License Management Section */}
        <section className="py-12 pb-24">
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-8">
            <LicenseForm />
            
            <motion.div
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: 0.5, delay: 0.1 }}
              className="glass-effect p-8 rounded-lg"
            >
              <h2 className="text-2xl font-bold mb-4">How It Works</h2>
              <div className="space-y-4">
                <StepItem
                  number={1}
                  title="Connect Wallet"
                  description="Connect your Ethereum wallet to interact with the platform"
                />
                <StepItem
                  number={2}
                  title="Submit License"
                  description="Submit encrypted license data with type, scope, and expiration"
                />
                <StepItem
                  number={3}
                  title="Validate Against Policies"
                  description="License is validated against encrypted policy rules using FHE"
                />
                <StepItem
                  number={4}
                  title="Monitor Compliance"
                  description="View aggregated compliance metrics on the dashboard"
                />
              </div>
            </motion.div>
          </div>
        </section>
      </main>

      {/* Footer */}
      <footer className="border-t glass-effect py-8 mt-12">
        <div className="container mx-auto px-4 sm:px-8 text-center max-w-7xl">
          <p className="text-sm text-muted-foreground">
            Built with Zama&apos;s FHEVM • Privacy-Preserving License Management on Ethereum
          </p>
        </div>
      </footer>

      <Toaster />
    </div>
  );
}

function StepItem({
  number,
  title,
  description,
}: {
  number: number;
  title: string;
  description: string;
}) {
  return (
    <motion.div
      initial={{ opacity: 0, x: -20 }}
      animate={{ opacity: 1, x: 0 }}
      transition={{ delay: number * 0.1 }}
      className="flex gap-4 items-start group"
    >
      <div className="flex-shrink-0 w-8 h-8 rounded-full bg-primary/20 flex items-center justify-center text-primary font-bold group-hover:scale-110 transition-transform">
        {number}
      </div>
      <div>
        <h3 className="font-semibold mb-1">{title}</h3>
        <p className="text-sm text-muted-foreground">{description}</p>
      </div>
    </motion.div>
  );
}

