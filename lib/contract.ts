export const CONTRACT_ADDRESS = (process.env.NEXT_PUBLIC_LICENSE_MANAGER_ADDRESS ||
  "0x0000000000000000000000000000000000000000") as `0x${string}`;

export const CONTRACT_ABI = [
  {
    type: "function",
    name: "submitLicense",
    inputs: [
      { name: "licenseId", type: "bytes32" },
      { name: "licenseType", type: "uint32" },
      { name: "issuer", type: "uint64" },
      { name: "scope", type: "uint32" },
      { name: "expiry", type: "uint64" },
      { name: "conditions", type: "uint32" },
    ],
    outputs: [],
    stateMutability: "nonpayable",
  },
  {
    type: "function",
    name: "validateLicense",
    inputs: [
      { name: "licenseId", type: "bytes32" },
      { name: "policyId", type: "bytes32" },
    ],
    outputs: [],
    stateMutability: "nonpayable",
  },
  {
    type: "function",
    name: "checkExpiration",
    inputs: [{ name: "licenseId", type: "bytes32" }],
    outputs: [],
    stateMutability: "nonpayable",
  },
  {
    type: "function",
    name: "createPolicy",
    inputs: [
      { name: "policyId", type: "bytes32" },
      { name: "requiredType", type: "uint32" },
      { name: "minimumExpiry", type: "uint64" },
      { name: "requiredScope", type: "uint32" },
    ],
    outputs: [],
    stateMutability: "nonpayable",
  },
  {
    type: "function",
    name: "getValidationStatus",
    inputs: [{ name: "licenseId", type: "bytes32" }],
    outputs: [{ name: "", type: "uint8" }],
    stateMutability: "view",
  },
  {
    type: "function",
    name: "getLicenseDetails",
    inputs: [{ name: "licenseId", type: "bytes32" }],
    outputs: [
      { name: "licenseType", type: "uint32" },
      { name: "issuer", type: "uint64" },
      { name: "scope", type: "uint32" },
      { name: "expiry", type: "uint64" },
      { name: "conditions", type: "uint32" },
      { name: "owner", type: "address" },
      { name: "status", type: "uint8" },
    ],
    stateMutability: "view",
  },
  {
    type: "function",
    name: "getComplianceDashboard",
    inputs: [],
    outputs: [
      { name: "active", type: "uint32" },
      { name: "validated", type: "uint32" },
      { name: "expired", type: "uint32" },
    ],
    stateMutability: "view",
  },
  {
    type: "function",
    name: "authorizeViewer",
    inputs: [{ name: "viewer", type: "address" }],
    outputs: [],
    stateMutability: "nonpayable",
  },
  {
    type: "function",
    name: "licenseExists",
    inputs: [{ name: "licenseId", type: "bytes32" }],
    outputs: [{ name: "", type: "bool" }],
    stateMutability: "view",
  },
  {
    type: "function",
    name: "totalActiveLicenses",
    inputs: [],
    outputs: [{ name: "", type: "uint32" }],
    stateMutability: "view",
  },
  {
    type: "function",
    name: "totalValidatedLicenses",
    inputs: [],
    outputs: [{ name: "", type: "uint32" }],
    stateMutability: "view",
  },
  {
    type: "function",
    name: "totalExpiredLicenses",
    inputs: [],
    outputs: [{ name: "", type: "uint32" }],
    stateMutability: "view",
  },
  {
    type: "event",
    name: "LicenseSubmitted",
    inputs: [
      { name: "licenseId", type: "bytes32", indexed: true },
      { name: "owner", type: "address", indexed: true },
      { name: "licenseType", type: "uint32", indexed: false },
      { name: "expiry", type: "uint64", indexed: false },
    ],
  },
  {
    type: "event",
    name: "LicenseValidated",
    inputs: [
      { name: "licenseId", type: "bytes32", indexed: true },
      { name: "policyId", type: "bytes32", indexed: true },
      { name: "status", type: "uint8", indexed: false },
    ],
  },
  {
    type: "event",
    name: "PolicyCreated",
    inputs: [
      { name: "policyId", type: "bytes32", indexed: true },
      { name: "requiredType", type: "uint32", indexed: false },
      { name: "minimumExpiry", type: "uint64", indexed: false },
    ],
  },
] as const;

export const LICENSE_TYPES = {
  BASIC: 1,
  PREMIUM: 2,
  ENTERPRISE: 3,
} as const;

export const SCOPES = {
  READ: 1,
  WRITE: 2,
  EXECUTE: 4,
  ADMIN: 8,
} as const;

export const VALIDATION_STATUS = {
  0: "Pending",
  1: "Valid",
  2: "Invalid",
  3: "Expired",
} as const;

