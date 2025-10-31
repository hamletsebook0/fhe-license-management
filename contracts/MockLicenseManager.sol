// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title MockLicenseManager
 * @notice Mock version of FHE License Manager for Sepolia deployment
 * @dev This demonstrates the FHE functionality using regular Solidity
 * In production, data would be encrypted. This is for testing/demo purposes.
 */
contract MockLicenseManager {
    struct License {
        uint32 licenseType;
        uint64 issuer;
        uint32 scope;
        uint64 expiry;
        uint32 conditions;
        bool exists;
        address owner;
    }

    struct PolicyRule {
        uint32 requiredType;
        uint64 minimumExpiry;
        uint32 requiredScope;
        bool active;
    }

    enum ValidationStatus {
        Pending,
        Valid,
        Invalid,
        Expired
    }

    // Mappings
    mapping(bytes32 => License) private licenses;
    mapping(bytes32 => PolicyRule) private policies;
    mapping(bytes32 => ValidationStatus) private validationStatus;
    mapping(address => bool) public authorizedViewers;

    // Aggregated compliance data
    uint32 public totalActiveLicenses;
    uint32 public totalValidatedLicenses;
    uint32 public totalExpiredLicenses;

    // Events
    event LicenseSubmitted(
        bytes32 indexed licenseId,
        address indexed owner,
        uint32 licenseType,
        uint64 expiry
    );
    event LicenseValidated(
        bytes32 indexed licenseId,
        bytes32 indexed policyId,
        ValidationStatus status
    );
    event PolicyCreated(
        bytes32 indexed policyId,
        uint32 requiredType,
        uint64 minimumExpiry
    );
    event ViewerAuthorized(address indexed viewer);
    event ViewerRevoked(address indexed viewer);
    event LicenseShared(bytes32 indexed licenseId, address indexed recipient);

    modifier onlyLicenseOwner(bytes32 licenseId) {
        require(licenses[licenseId].owner == msg.sender, "Not license owner");
        _;
    }

    modifier onlyAuthorizedViewer() {
        require(authorizedViewers[msg.sender], "Not authorized viewer");
        _;
    }

    /**
     * @notice Submit a new license for validation
     * @param licenseId Unique identifier for the license
     * @param licenseType Type of license
     * @param issuer Issuer ID
     * @param scope License scope/permissions (bitfield)
     * @param expiry Expiration timestamp
     * @param conditions Additional conditions
     */
    function submitLicense(
        bytes32 licenseId,
        uint32 licenseType,
        uint64 issuer,
        uint32 scope,
        uint64 expiry,
        uint32 conditions
    ) external {
        require(!licenses[licenseId].exists, "License already exists");
        require(expiry > block.timestamp, "License already expired");

        licenses[licenseId] = License({
            licenseType: licenseType,
            issuer: issuer,
            scope: scope,
            expiry: expiry,
            conditions: conditions,
            exists: true,
            owner: msg.sender
        });

        validationStatus[licenseId] = ValidationStatus.Pending;
        totalActiveLicenses++;

        emit LicenseSubmitted(licenseId, msg.sender, licenseType, expiry);
    }

    /**
     * @notice Create a new policy rule for validation
     * @param policyId Unique identifier for the policy
     * @param requiredType Required license type
     * @param minimumExpiry Minimum expiry timestamp
     * @param requiredScope Required scope (bitfield)
     */
    function createPolicy(
        bytes32 policyId,
        uint32 requiredType,
        uint64 minimumExpiry,
        uint32 requiredScope
    ) external {
        require(!policies[policyId].active, "Policy already exists");

        policies[policyId] = PolicyRule({
            requiredType: requiredType,
            minimumExpiry: minimumExpiry,
            requiredScope: requiredScope,
            active: true
        });

        emit PolicyCreated(policyId, requiredType, minimumExpiry);
    }

    /**
     * @notice Validate a license against a policy
     * @param licenseId The license to validate
     * @param policyId The policy to validate against
     */
    function validateLicense(bytes32 licenseId, bytes32 policyId) external {
        require(licenses[licenseId].exists, "License does not exist");
        require(policies[policyId].active, "Policy not active");

        License storage license = licenses[licenseId];
        PolicyRule storage policy = policies[policyId];

        // Check if license type matches
        bool typeMatch = license.licenseType == policy.requiredType;

        // Check if expiry is valid
        bool expiryValid = license.expiry > policy.minimumExpiry;

        // Check if scope is sufficient (bitwise AND for permission checks)
        bool scopeValid = (license.scope & policy.requiredScope) == policy.requiredScope;

        // Determine validation status
        ValidationStatus status;
        if (typeMatch && expiryValid && scopeValid) {
            status = ValidationStatus.Valid;
            totalValidatedLicenses++;
        } else {
            status = ValidationStatus.Invalid;
        }

        validationStatus[licenseId] = status;

        emit LicenseValidated(licenseId, policyId, status);
    }

    /**
     * @notice Check if a license has expired
     * @param licenseId The license to check
     */
    function checkExpiration(bytes32 licenseId) external {
        require(licenses[licenseId].exists, "License does not exist");

        License storage license = licenses[licenseId];

        if (uint64(block.timestamp) >= license.expiry) {
            ValidationStatus oldStatus = validationStatus[licenseId];
            
            if (oldStatus != ValidationStatus.Expired) {
                validationStatus[licenseId] = ValidationStatus.Expired;
                totalExpiredLicenses++;
                
                if (oldStatus == ValidationStatus.Valid) {
                    totalValidatedLicenses--;
                }
                
                emit LicenseValidated(licenseId, bytes32(0), ValidationStatus.Expired);
            }
        }
    }

    /**
     * @notice Authorize a viewer to see aggregated compliance data
     * @param viewer Address to authorize
     */
    function authorizeViewer(address viewer) external {
        require(viewer != address(0), "Invalid address");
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
     * @notice Get validation status for a license
     * @param licenseId The license ID
     * @return status The validation status
     */
    function getValidationStatus(bytes32 licenseId)
        external
        view
        returns (ValidationStatus)
    {
        require(
            licenses[licenseId].owner == msg.sender || authorizedViewers[msg.sender],
            "Not authorized"
        );
        return validationStatus[licenseId];
    }

    /**
     * @notice Get license details (only owner or authorized viewers)
     * @param licenseId The license ID
     */
    function getLicenseDetails(bytes32 licenseId)
        external
        view
        returns (
            uint32 licenseType,
            uint64 issuer,
            uint32 scope,
            uint64 expiry,
            uint32 conditions,
            address owner,
            ValidationStatus status
        )
    {
        require(
            licenses[licenseId].owner == msg.sender || authorizedViewers[msg.sender],
            "Not authorized"
        );
        
        License storage license = licenses[licenseId];
        require(license.exists, "License does not exist");

        return (
            license.licenseType,
            license.issuer,
            license.scope,
            license.expiry,
            license.conditions,
            license.owner,
            validationStatus[licenseId]
        );
    }

    /**
     * @notice Get policy details
     * @param policyId The policy ID
     */
    function getPolicyDetails(bytes32 policyId)
        external
        view
        returns (
            uint32 requiredType,
            uint64 minimumExpiry,
            uint32 requiredScope,
            bool active
        )
    {
        PolicyRule storage policy = policies[policyId];
        require(policy.active, "Policy not active");

        return (
            policy.requiredType,
            policy.minimumExpiry,
            policy.requiredScope,
            policy.active
        );
    }

    /**
     * @notice Get aggregated compliance dashboard data
     * @return active Count of active licenses
     * @return validated Count of validated licenses
     * @return expired Count of expired licenses
     */
    function getComplianceDashboard()
        external
        view
        onlyAuthorizedViewer
        returns (uint32 active, uint32 validated, uint32 expired)
    {
        return (totalActiveLicenses, totalValidatedLicenses, totalExpiredLicenses);
    }

    /**
     * @notice Share license data with another address
     * @param licenseId The license ID
     * @param recipient Address to share with
     */
    function shareLicenseData(bytes32 licenseId, address recipient)
        external
        onlyLicenseOwner(licenseId)
    {
        require(recipient != address(0), "Invalid recipient");
        emit LicenseShared(licenseId, recipient);
    }

    /**
     * @notice Check if a license exists
     * @param licenseId The license ID
     */
    function licenseExists(bytes32 licenseId) external view returns (bool) {
        return licenses[licenseId].exists;
    }

    /**
     * @notice Check if a policy is active
     * @param policyId The policy ID
     */
    function policyActive(bytes32 policyId) external view returns (bool) {
        return policies[policyId].active;
    }

    /**
     * @notice Deactivate a policy
     * @param policyId The policy ID
     */
    function deactivatePolicy(bytes32 policyId) external {
        require(policies[policyId].active, "Policy not active");
        policies[policyId].active = false;
    }
}

