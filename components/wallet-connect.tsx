"use client";

import { useAccount, useConnect, useDisconnect } from "wagmi";
import { Button } from "@/components/ui/button";
import { formatAddress } from "@/lib/utils";
import { Wallet, LogOut } from "lucide-react";
import { motion } from "framer-motion";

export function WalletConnect() {
  const { address, isConnected } = useAccount();
  const { connect, connectors } = useConnect();
  const { disconnect } = useDisconnect();

  if (isConnected && address) {
    return (
      <motion.div
        initial={{ opacity: 0, scale: 0.95 }}
        animate={{ opacity: 1, scale: 1 }}
        className="flex items-center gap-3"
      >
        <div className="px-4 py-2 rounded-md glass-effect">
          <p className="text-sm font-medium">{formatAddress(address)}</p>
        </div>
        <Button
          variant="outline"
          size="sm"
          onClick={() => disconnect()}
          className="group"
        >
          <LogOut className="w-4 h-4 mr-2 transition-transform group-hover:scale-110" />
          Disconnect
        </Button>
      </motion.div>
    );
  }

  return (
    <div className="flex gap-2">
      {connectors.map((connector) => (
        <motion.div
          key={connector.id}
          whileHover={{ scale: 1.05 }}
          whileTap={{ scale: 0.95 }}
        >
          <Button
            onClick={() => connect({ connector })}
            className="group"
          >
            <Wallet className="w-4 h-4 mr-2 transition-transform group-hover:rotate-12" />
            Connect Wallet
          </Button>
        </motion.div>
      ))}
    </div>
  );
}

