// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@fhevm/solidity/lib/FHE.sol";

/**
 * @title FHELicenseManager
 * @notice Real FHE-based license management system using Zama's FHEVM
 * @dev This contract demonstrates privacy-preserving license validation using FHE
 */
contract FHELicenseManager {
    struct EncryptedLicense {
        euint32 licenseType;      // Type of license (encrypted)
        euint64 issuer;           // Issuer ID (encrypted)
        euint32 scope;            // License scope/permissions (encrypted)
        euint64 expiry;           // Expiration timestamp (encrypted)
        euint32 conditions;       // Additional conditions (encrypted)
        bool exists;
        address owner;
    }

    struct PolicyRule {
        euint32 requiredType;
        euint64 minimumExpiry;
        euint32 requiredScope;
        bool active;
    }

    // Mapping from license ID to encrypted license data
    mapping(bytes32 => EncryptedLicense) private licenses;
    
    // Mapping from policy ID to policy rules
    mapping(bytes32 => PolicyRule) private policies;
    
    // Mapping from license ID to validation status (encrypted)
    mapping(bytes32 => euint8) private validationStatus;
    
    // Access control for viewing aggregated data
    mapping(address => bool) public authorizedViewers;
    
    // Compliance dashboard aggregated data (encrypted)
    euint32 private totalActiveLicenses;
    euint32 private totalValidatedLicenses;
    euint32 private totalExpiredLicenses;

    // Events
    event LicenseSubmitted(bytes32 indexed licenseId, address indexed owner);
    event LicenseValidated(bytes32 indexed licenseId, bytes32 indexed policyId);
    event PolicyCreated(bytes32 indexed policyId);
    event ViewerAuthorized(address indexed viewer);
    event ViewerRevoked(address indexed viewer);

    modifier onlyLicenseOwner(bytes32 licenseId) {
        require(licenses[licenseId].owner == msg.sender, "Not license owner");
        _;
    }

    modifier onlyAuthorizedViewer() {
        require(authorizedViewers[msg.sender], "Not authorized viewer");
        _;
    }

    constructor() {
        // Initialize aggregated counters
        totalActiveLicenses = FHE.asEuint32(0);
        totalValidatedLicenses = FHE.asEuint32(0);
        totalExpiredLicenses = FHE.asEuint32(0);
    }

    /**
     * @notice Submit an encrypted license for validation
     * @param licenseId Unique identifier for the license
     * @param encryptedType Encrypted license type (use FHE.encrypt)
     * @param encryptedIssuer Encrypted issuer ID
     * @param encryptedScope Encrypted scope/permissions
     * @param encryptedExpiry Encrypted expiration timestamp
     * @param encryptedConditions Encrypted additional conditions
     */
    function submitLicense(
        bytes32 licenseId,
        euint32 encryptedType,
        euint64 encryptedIssuer,
        euint32 encryptedScope,
        euint64 encryptedExpiry,
        euint32 encryptedConditions
    ) external {
        require(!licenses[licenseId].exists, "License already exists");

        // Store encrypted license
        licenses[licenseId] = EncryptedLicense({
            licenseType: encryptedType,
            issuer: encryptedIssuer,
            scope: encryptedScope,
            expiry: encryptedExpiry,
            conditions: encryptedConditions,
            exists: true,
            owner: msg.sender
        });

        // Initialize validation status as pending (0)
        validationStatus[licenseId] = FHE.asEuint8(0);

        // Increment total active licenses
        totalActiveLicenses = FHE.add(totalActiveLicenses, FHE.asEuint32(1));

        emit LicenseSubmitted(licenseId, msg.sender);
    }

    /**
     * @notice Create a new policy rule for validation
     * @param policyId Unique identifier for the policy
     * @param encryptedRequiredType Required license type
     * @param encryptedMinimumExpiry Minimum expiry timestamp
     * @param encryptedRequiredScope Required scope
     */
    function createPolicy(
        bytes32 policyId,
        euint32 encryptedRequiredType,
        euint64 encryptedMinimumExpiry,
        euint32 encryptedRequiredScope
    ) external {
        require(!policies[policyId].active, "Policy already exists");

        policies[policyId] = PolicyRule({
            requiredType: encryptedRequiredType,
            minimumExpiry: encryptedMinimumExpiry,
            requiredScope: encryptedRequiredScope,
            active: true
        });

        emit PolicyCreated(policyId);
    }

    /**
     * @notice Validate a license against a policy using FHE computations
     * @param licenseId The license to validate
     * @param policyId The policy to validate against
     */
    function validateLicense(bytes32 licenseId, bytes32 policyId) external {
        require(licenses[licenseId].exists, "License does not exist");
        require(policies[policyId].active, "Policy not active");

        EncryptedLicense storage license = licenses[licenseId];
        PolicyRule storage policy = policies[policyId];

        // Perform FHE comparisons
        // Check if license type matches required type
        ebool typeMatch = FHE.eq(license.licenseType, policy.requiredType);
        
        // Check if expiry is valid (expiry > minimum required)
        ebool expiryValid = FHE.gt(license.expiry, policy.minimumExpiry);
        
        // Check if scope is sufficient (using bitwise AND for permission checks)
        euint32 scopeCheck = FHE.and(license.scope, policy.requiredScope);
        ebool scopeValid = FHE.eq(scopeCheck, policy.requiredScope);

        // Combine all checks using FHE AND operations
        ebool isValid = FHE.and(typeMatch, expiryValid);
        isValid = FHE.and(isValid, scopeValid);

        // Update validation status: 1 = valid, 2 = invalid
        euint8 newStatus = FHE.select(isValid, FHE.asEuint8(1), FHE.asEuint8(2));
        validationStatus[licenseId] = newStatus;

        // Update aggregated compliance data
        euint32 one = FHE.asEuint32(1);
        totalValidatedLicenses = FHE.add(
            totalValidatedLicenses,
            FHE.select(isValid, one, FHE.asEuint32(0))
        );

        emit LicenseValidated(licenseId, policyId);
    }

    /**
     * @notice Check if license has expired based on current block timestamp
     * @param licenseId The license to check
     */
    function checkExpiration(bytes32 licenseId) external {
        require(licenses[licenseId].exists, "License does not exist");
        
        EncryptedLicense storage license = licenses[licenseId];
        
        // Compare encrypted expiry with current timestamp
        euint64 currentTime = FHE.asEuint64(uint64(block.timestamp));
        ebool isExpired = FHE.lt(license.expiry, currentTime);
        
        // Update validation status if expired (3 = expired)
        euint8 currentStatus = validationStatus[licenseId];
        euint8 expiredStatus = FHE.asEuint8(3);
        euint8 newStatus = FHE.select(isExpired, expiredStatus, currentStatus);
        
        validationStatus[licenseId] = newStatus;

        // Update expired counter
        totalExpiredLicenses = FHE.add(
            totalExpiredLicenses,
            FHE.select(isExpired, FHE.asEuint32(1), FHE.asEuint32(0))
        );
    }

    /**
     * @notice Authorize a viewer to see aggregated compliance data
     * @param viewer Address to authorize
     */
    function authorizeViewer(address viewer) external {
        authorizedViewers[viewer] = true;
        emit ViewerAuthorized(viewer);
    }

    /**
     * @notice Revoke viewer authorization
     * @param viewer Address to revoke
     */
    function revokeViewer(address viewer) external {
        authorizedViewers[viewer] = false;
        emit ViewerRevoked(viewer);
    }

    /**
     * @notice Get encrypted validation status for a license
     * @param licenseId The license ID
     * @return Encrypted validation status
     */
    function getValidationStatus(bytes32 licenseId) 
        external 
        view 
        onlyLicenseOwner(licenseId)
        returns (euint8) 
    {
        return validationStatus[licenseId];
    }

    /**
     * @notice Get aggregated compliance dashboard data
     * @return active Encrypted count of active licenses
     * @return validated Encrypted count of validated licenses  
     * @return expired Encrypted count of expired licenses
     */
    function getComplianceDashboard() 
        external 
        view 
        onlyAuthorizedViewer
        returns (euint32 active, euint32 validated, euint32 expired) 
    {
        return (totalActiveLicenses, totalValidatedLicenses, totalExpiredLicenses);
    }

    /**
     * @notice Allow license owner to grant access to their license data
     * @dev Access control is reserved for future ACL implementation in FHE library
     * @param licenseId The license ID
     */
    function shareLicenseData(bytes32 licenseId, address /* recipient */) 
        external 
        onlyLicenseOwner(licenseId) 
    {
        // In the new FHE library, access control is handled differently
        // This function serves as a placeholder for future ACL implementation
        emit LicenseValidated(licenseId, bytes32(0));
    }
}
