"use client";

import { useEffect, useState } from "react";
import { useReadContract } from "wagmi";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { CONTRACT_ADDRESS, CONTRACT_ABI } from "@/lib/contract";
import { BarChart3, CheckCircle2, XCircle, Clock } from "lucide-react";
import { motion } from "framer-motion";

export function ComplianceDashboard() {
  const [stats, setStats] = useState({
    active: 0,
    validated: 0,
    expired: 0,
  });

  const { data: activeLicenses } = useReadContract({
    address: CONTRACT_ADDRESS,
    abi: CONTRACT_ABI,
    functionName: "totalActiveLicenses",
  });

  const { data: validatedLicenses } = useReadContract({
    address: CONTRACT_ADDRESS,
    abi: CONTRACT_ABI,
    functionName: "totalValidatedLicenses",
  });

  const { data: expiredLicenses } = useReadContract({
    address: CONTRACT_ADDRESS,
    abi: CONTRACT_ABI,
    functionName: "totalExpiredLicenses",
  });

  useEffect(() => {
    if (activeLicenses !== undefined) {
      setStats((prev) => ({ ...prev, active: Number(activeLicenses) }));
    }
    if (validatedLicenses !== undefined) {
      setStats((prev) => ({ ...prev, validated: Number(validatedLicenses) }));
    }
    if (expiredLicenses !== undefined) {
      setStats((prev) => ({ ...prev, expired: Number(expiredLicenses) }));
    }
  }, [activeLicenses, validatedLicenses, expiredLicenses]);

  const statCards = [
    {
      title: "Active Licenses",
      value: stats.active,
      icon: Clock,
      color: "text-blue-500",
      bgColor: "bg-blue-500/10",
    },
    {
      title: "Validated",
      value: stats.validated,
      icon: CheckCircle2,
      color: "text-green-500",
      bgColor: "bg-green-500/10",
    },
    {
      title: "Expired",
      value: stats.expired,
      icon: XCircle,
      color: "text-red-500",
      bgColor: "bg-red-500/10",
    },
  ];

  return (
    <motion.div
      initial={{ opacity: 0, y: 20 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.5, delay: 0.2 }}
      className="max-w-6xl mx-auto"
    >
      <Card className="hover:shadow-lg transition-shadow duration-300">
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <BarChart3 className="w-6 h-6 text-primary" />
            Compliance Dashboard
          </CardTitle>
          <CardDescription>
            Aggregated license statistics and compliance metrics
          </CardDescription>
        </CardHeader>
        <CardContent>
          <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
            {statCards.map((stat, index) => (
              <motion.div
                key={stat.title}
                initial={{ opacity: 0, scale: 0.9 }}
                animate={{ opacity: 1, scale: 1 }}
                transition={{ delay: index * 0.1 }}
                whileHover={{ scale: 1.05 }}
                className={`p-6 rounded-lg ${stat.bgColor} border border-border transition-all duration-300`}
              >
                <div className="flex items-center justify-between">
                  <div>
                    <p className="text-sm font-medium text-muted-foreground">
                      {stat.title}
                    </p>
                    <p className="text-3xl font-bold mt-2">{stat.value}</p>
                  </div>
                  <stat.icon className={`w-8 h-8 ${stat.color}`} />
                </div>
              </motion.div>
            ))}
          </div>
        </CardContent>
      </Card>
    </motion.div>
  );
}

