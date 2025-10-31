import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";
import { keccak256, toUtf8Bytes } from "ethers";

const MockLicenseManagerModule = buildModule("MockLicenseManagerModule", (m) => {
  // Deploy the Mock License Manager contract
  const mockLicenseManager = m.contract("MockLicenseManager", []);
  
  // Create a sample policy after deployment
  const policyId = keccak256(toUtf8Bytes("DEFAULT_POLICY"));
  const currentTime = Math.floor(Date.now() / 1000);
  const minimumExpiry = currentTime + (30 * 24 * 60 * 60); // 30 days from now
  
  // Call createPolicy function after deployment
  m.call(mockLicenseManager, "createPolicy", [
    policyId,
    1, // TYPE_BASIC
    minimumExpiry,
    1  // SCOPE_READ
  ]);
  
  return { mockLicenseManager };
});

export default MockLicenseManagerModule;