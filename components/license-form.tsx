"use client";

import { useState } from "react";
import { useAccount, useWriteContract, useWaitForTransactionReceipt } from "wagmi";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { CONTRACT_ADDRESS, CONTRACT_ABI, LICENSE_TYPES, SCOPES } from "@/lib/contract";
import { useToast } from "@/components/ui/use-toast";
import { Loader2, FileCheck } from "lucide-react";
import { motion } from "framer-motion";
import { keccak256, toHex } from "viem";

export function LicenseForm() {
  const { address, isConnected } = useAccount();
  const { toast } = useToast();
  const [formData, setFormData] = useState({
    licenseType: "1",
    issuer: "",
    scope: "1",
    expiryDays: "365",
    conditions: "0",
  });

  const { writeContract, data: hash, isPending } = useWriteContract();
  const { isLoading: isConfirming, isSuccess } = useWaitForTransactionReceipt({
    hash,
  });

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();

    if (!isConnected || !address) {
      toast({
        title: "Wallet not connected",
        description: "Please connect your wallet to submit a license.",
      });
      return;
    }

    try {
      // Generate unique license ID
      const timestamp = Date.now();
      const licenseId = keccak256(toHex(`${address}-${timestamp}`));

      // Calculate expiry timestamp
      const expiryTimestamp = Math.floor(Date.now() / 1000) + (parseInt(formData.expiryDays) * 24 * 60 * 60);

      writeContract({
        address: CONTRACT_ADDRESS,
        abi: CONTRACT_ABI,
        functionName: "submitLicense",
        args: [
          licenseId,
          parseInt(formData.licenseType),
          BigInt(formData.issuer || "0"),
          parseInt(formData.scope),
          BigInt(expiryTimestamp),
          parseInt(formData.conditions),
        ],
      });

      toast({
        title: "Submitting license...",
        description: "Please confirm the transaction in your wallet.",
      });
    } catch (error) {
      console.error(error);
      toast({
        title: "Error",
        description: "Failed to submit license. Please try again.",
      });
    }
  };

  if (isSuccess) {
    setTimeout(() => {
      toast({
        title: "Success!",
        description: "Your license has been submitted successfully.",
      });
    }, 500);
  }

  return (
    <motion.div
      initial={{ opacity: 0, y: 20 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.5 }}
    >
      <Card className="hover:shadow-lg transition-shadow duration-300">
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <FileCheck className="w-6 h-6 text-primary" />
            Submit New License
          </CardTitle>
          <CardDescription>
            Submit an encrypted license for validation on the blockchain
          </CardDescription>
        </CardHeader>
        <CardContent>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="space-y-2">
              <Label htmlFor="licenseType">License Type</Label>
              <select
                id="licenseType"
                value={formData.licenseType}
                onChange={(e) => setFormData({ ...formData, licenseType: e.target.value })}
                className="flex h-10 w-full rounded-md border border-input bg-background px-3 py-2 text-sm ring-offset-background focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring transition-all"
              >
                <option value={LICENSE_TYPES.BASIC}>Basic</option>
                <option value={LICENSE_TYPES.PREMIUM}>Premium</option>
                <option value={LICENSE_TYPES.ENTERPRISE}>Enterprise</option>
              </select>
            </div>

            <div className="space-y-2">
              <Label htmlFor="issuer">Issuer ID</Label>
              <Input
                id="issuer"
                type="number"
                placeholder="Enter issuer ID"
                value={formData.issuer}
                onChange={(e) => setFormData({ ...formData, issuer: e.target.value })}
                required
              />
            </div>

            <div className="space-y-2">
              <Label htmlFor="scope">Permissions Scope</Label>
              <select
                id="scope"
                value={formData.scope}
                onChange={(e) => setFormData({ ...formData, scope: e.target.value })}
                className="flex h-10 w-full rounded-md border border-input bg-background px-3 py-2 text-sm ring-offset-background focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring transition-all"
              >
                <option value={SCOPES.READ}>Read</option>
                <option value={SCOPES.WRITE}>Write</option>
                <option value={SCOPES.READ | SCOPES.WRITE}>Read + Write</option>
                <option value={SCOPES.EXECUTE}>Execute</option>
                <option value={SCOPES.ADMIN}>Admin</option>
              </select>
            </div>

            <div className="space-y-2">
              <Label htmlFor="expiryDays">Expiry (Days from now)</Label>
              <Input
                id="expiryDays"
                type="number"
                placeholder="365"
                value={formData.expiryDays}
                onChange={(e) => setFormData({ ...formData, expiryDays: e.target.value })}
                required
                min="1"
              />
            </div>

            <div className="space-y-2">
              <Label htmlFor="conditions">Additional Conditions (Optional)</Label>
              <Input
                id="conditions"
                type="number"
                placeholder="0"
                value={formData.conditions}
                onChange={(e) => setFormData({ ...formData, conditions: e.target.value })}
              />
            </div>

            <Button
              type="submit"
              className="w-full"
              disabled={!isConnected || isPending || isConfirming}
            >
              {isPending || isConfirming ? (
                <>
                  <Loader2 className="mr-2 h-4 w-4 animate-spin" />
                  {isPending ? "Confirming..." : "Submitting..."}
                </>
              ) : (
                "Submit License"
              )}
            </Button>
          </form>
        </CardContent>
      </Card>
    </motion.div>
  );
}

