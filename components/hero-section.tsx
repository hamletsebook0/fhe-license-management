"use client";

import { motion } from "framer-motion";
import { Shield, Lock, Database } from "lucide-react";

export function HeroSection() {
  const features = [
    {
      icon: Shield,
      title: "Privacy-Preserving",
      description: "Validate licenses without revealing sensitive data",
    },
    {
      icon: Lock,
      title: "FHE Encryption",
      description: "Fully Homomorphic Encryption for secure computation",
    },
    {
      icon: Database,
      title: "On-Chain Storage",
      description: "Decentralized and tamper-proof license management",
    },
  ];

  return (
    <div className="relative overflow-hidden py-16 sm:py-24">
      <div className="absolute inset-0 -z-10 opacity-20">
        <div className="absolute inset-0 bg-gradient-to-r from-primary/20 via-purple-500/20 to-pink-500/20 animate-float" />
      </div>

      <div className="mx-auto max-w-6xl px-6 lg:px-8">
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.8 }}
          className="text-center"
        >
          <motion.h1
            className="text-4xl font-bold tracking-tight sm:text-6xl mb-6"
            initial={{ opacity: 0, scale: 0.9 }}
            animate={{ opacity: 1, scale: 1 }}
            transition={{ duration: 0.5 }}
          >
            <span className="gradient-text">Privacy-Preserving</span>
            <br />
            License Management
          </motion.h1>

          <motion.p
            className="mt-6 text-lg leading-8 text-muted-foreground max-w-2xl mx-auto"
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            transition={{ delay: 0.3, duration: 0.5 }}
          >
            Manage and validate software licenses on-chain using Fully Homomorphic
            Encryption. Ensure compliance while preserving privacy and data
            confidentiality.
          </motion.p>
        </motion.div>

        <motion.div
          className="mt-16 grid grid-cols-1 gap-8 sm:grid-cols-3"
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          transition={{ delay: 0.5, duration: 0.5 }}
        >
          {features.map((feature, index) => (
            <motion.div
              key={feature.title}
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ delay: 0.6 + index * 0.1 }}
              whileHover={{ scale: 1.05, y: -5 }}
              className="relative group"
            >
              <div className="glass-effect p-8 rounded-xl h-full transition-all duration-300 hover:shadow-xl">
                <div className="flex items-center justify-center w-12 h-12 rounded-lg bg-primary/10 mb-4 group-hover:bg-primary/20 transition-colors">
                  <feature.icon className="w-6 h-6 text-primary" />
                </div>
                <h3 className="text-xl font-semibold mb-2">{feature.title}</h3>
                <p className="text-muted-foreground">{feature.description}</p>
              </div>
            </motion.div>
          ))}
        </motion.div>
      </div>
    </div>
  );
}

