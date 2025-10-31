import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

const FHELicenseManagerModule = buildModule("FHELicenseManagerModule", (m) => {
  // Deploy the FHE License Manager contract
  const fheLicenseManager = m.contract("FHELicenseManager", []);
  
  return { fheLicenseManager };
});

export default FHELicenseManagerModule;
