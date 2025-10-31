// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "forge-std/Test.sol";
import "./MockLicenseManager.sol";

contract MockLicenseManagerTest is Test {
    MockLicenseManager public manager;
    
    address public owner;
    address public user1;
    address public user2;
    address public viewer;

    bytes32 constant LICENSE_ID_1 = keccak256("LICENSE_1");
    bytes32 constant LICENSE_ID_2 = keccak256("LICENSE_2");
    bytes32 constant POLICY_ID_1 = keccak256("POLICY_1");
    bytes32 constant POLICY_ID_2 = keccak256("POLICY_2");

    // License types
    uint32 constant TYPE_BASIC = 1;
    uint32 constant TYPE_PREMIUM = 2;
    uint32 constant TYPE_ENTERPRISE = 3;

    // Scopes (bitfield)
    uint32 constant SCOPE_READ = 1;      // 0001
    uint32 constant SCOPE_WRITE = 2;     // 0010
    uint32 constant SCOPE_EXECUTE = 4;   // 0100
    uint32 constant SCOPE_ADMIN = 8;     // 1000

    function setUp() public {
        manager = new MockLicenseManager();
        owner = address(this);
        user1 = makeAddr("user1");
        user2 = makeAddr("user2");
        viewer = makeAddr("viewer");
    }

    function testSubmitLicense() public {
        uint64 expiry = uint64(block.timestamp + 365 days);
        
        vm.prank(user1);
        manager.submitLicense(
            LICENSE_ID_1,
            TYPE_BASIC,
            12345,
            SCOPE_READ,
            expiry,
            0
        );

        assertTrue(manager.licenseExists(LICENSE_ID_1));
        assertEq(manager.totalActiveLicenses(), 1);
    }

    function testSubmitLicenseFailsIfExists() public {
        uint64 expiry = uint64(block.timestamp + 365 days);
        
        vm.prank(user1);
        manager.submitLicense(
            LICENSE_ID_1,
            TYPE_BASIC,
            12345,
            SCOPE_READ,
            expiry,
            0
        );

        vm.prank(user1);
        vm.expectRevert("License already exists");
        manager.submitLicense(
            LICENSE_ID_1,
            TYPE_PREMIUM,
            12345,
            SCOPE_READ,
            expiry,
            0
        );
    }

    function testSubmitExpiredLicense() public {
        // Warp to future first, then use a past timestamp
        vm.warp(block.timestamp + 365 days);
        uint64 expiry = uint64(block.timestamp - 1 days);
        
        vm.prank(user1);
        vm.expectRevert("License already expired");
        manager.submitLicense(
            LICENSE_ID_1,
            TYPE_BASIC,
            12345,
            SCOPE_READ,
            expiry,
            0
        );
    }

    function testCreatePolicy() public {
        uint64 minimumExpiry = uint64(block.timestamp + 30 days);
        
        manager.createPolicy(
            POLICY_ID_1,
            TYPE_BASIC,
            minimumExpiry,
            SCOPE_READ
        );

        assertTrue(manager.policyActive(POLICY_ID_1));
    }

    function testCreatePolicyFailsIfExists() public {
        uint64 minimumExpiry = uint64(block.timestamp + 30 days);
        
        manager.createPolicy(
            POLICY_ID_1,
            TYPE_BASIC,
            minimumExpiry,
            SCOPE_READ
        );

        vm.expectRevert("Policy already exists");
        manager.createPolicy(
            POLICY_ID_1,
            TYPE_PREMIUM,
            minimumExpiry,
            SCOPE_WRITE
        );
    }

    function testValidateLicenseSuccess() public {
        // Create a license
        uint64 expiry = uint64(block.timestamp + 365 days);
        vm.prank(user1);
        manager.submitLicense(
            LICENSE_ID_1,
            TYPE_BASIC,
            12345,
            SCOPE_READ | SCOPE_WRITE,
            expiry,
            0
        );

        // Create a matching policy
        uint64 minimumExpiry = uint64(block.timestamp + 30 days);
        manager.createPolicy(
            POLICY_ID_1,
            TYPE_BASIC,
            minimumExpiry,
            SCOPE_READ
        );

        // Validate
        manager.validateLicense(LICENSE_ID_1, POLICY_ID_1);

        vm.prank(user1);
        MockLicenseManager.ValidationStatus status = manager.getValidationStatus(LICENSE_ID_1);
        assertEq(uint(status), uint(MockLicenseManager.ValidationStatus.Valid));
        assertEq(manager.totalValidatedLicenses(), 1);
    }

    function testValidateLicenseFailsWrongType() public {
        // Create a license
        uint64 expiry = uint64(block.timestamp + 365 days);
        vm.prank(user1);
        manager.submitLicense(
            LICENSE_ID_1,
            TYPE_BASIC,
            12345,
            SCOPE_READ,
            expiry,
            0
        );

        // Create a policy requiring different type
        uint64 minimumExpiry = uint64(block.timestamp + 30 days);
        manager.createPolicy(
            POLICY_ID_1,
            TYPE_PREMIUM,
            minimumExpiry,
            SCOPE_READ
        );

        // Validate
        manager.validateLicense(LICENSE_ID_1, POLICY_ID_1);

        vm.prank(user1);
        MockLicenseManager.ValidationStatus status = manager.getValidationStatus(LICENSE_ID_1);
        assertEq(uint(status), uint(MockLicenseManager.ValidationStatus.Invalid));
    }

    function testValidateLicenseFailsInsufficientScope() public {
        // Create a license with only READ scope
        uint64 expiry = uint64(block.timestamp + 365 days);
        vm.prank(user1);
        manager.submitLicense(
            LICENSE_ID_1,
            TYPE_BASIC,
            12345,
            SCOPE_READ,
            expiry,
            0
        );

        // Create a policy requiring READ and WRITE
        uint64 minimumExpiry = uint64(block.timestamp + 30 days);
        manager.createPolicy(
            POLICY_ID_1,
            TYPE_BASIC,
            minimumExpiry,
            SCOPE_READ | SCOPE_WRITE
        );

        // Validate
        manager.validateLicense(LICENSE_ID_1, POLICY_ID_1);

        vm.prank(user1);
        MockLicenseManager.ValidationStatus status = manager.getValidationStatus(LICENSE_ID_1);
        assertEq(uint(status), uint(MockLicenseManager.ValidationStatus.Invalid));
    }

    function testCheckExpiration() public {
        // Create a license that expires in 1 day
        uint64 expiry = uint64(block.timestamp + 1 days);
        vm.prank(user1);
        manager.submitLicense(
            LICENSE_ID_1,
            TYPE_BASIC,
            12345,
            SCOPE_READ,
            expiry,
            0
        );

        // Validate it first
        uint64 minimumExpiry = uint64(block.timestamp);
        manager.createPolicy(POLICY_ID_1, TYPE_BASIC, minimumExpiry, SCOPE_READ);
        manager.validateLicense(LICENSE_ID_1, POLICY_ID_1);

        // Check it's valid
        vm.prank(user1);
        MockLicenseManager.ValidationStatus status = manager.getValidationStatus(LICENSE_ID_1);
        assertEq(uint(status), uint(MockLicenseManager.ValidationStatus.Valid));

        // Fast forward past expiry
        vm.warp(block.timestamp + 2 days);

        // Check expiration
        manager.checkExpiration(LICENSE_ID_1);

        vm.prank(user1);
        status = manager.getValidationStatus(LICENSE_ID_1);
        assertEq(uint(status), uint(MockLicenseManager.ValidationStatus.Expired));
        assertEq(manager.totalExpiredLicenses(), 1);
    }

    function testAuthorizeViewer() public {
        manager.authorizeViewer(viewer);
        assertTrue(manager.authorizedViewers(viewer));
    }

    function testRevokeViewer() public {
        manager.authorizeViewer(viewer);
        assertTrue(manager.authorizedViewers(viewer));

        manager.revokeViewer(viewer);
        assertFalse(manager.authorizedViewers(viewer));
    }

    function testGetComplianceDashboard() public {
        // Authorize viewer
        manager.authorizeViewer(viewer);

        // Submit and validate multiple licenses
        uint64 expiry = uint64(block.timestamp + 365 days);
        
        vm.prank(user1);
        manager.submitLicense(LICENSE_ID_1, TYPE_BASIC, 12345, SCOPE_READ, expiry, 0);
        
        vm.prank(user2);
        manager.submitLicense(LICENSE_ID_2, TYPE_PREMIUM, 67890, SCOPE_WRITE, expiry, 0);

        uint64 minimumExpiry = uint64(block.timestamp + 30 days);
        manager.createPolicy(POLICY_ID_1, TYPE_BASIC, minimumExpiry, SCOPE_READ);
        
        manager.validateLicense(LICENSE_ID_1, POLICY_ID_1);

        // Get dashboard
        vm.prank(viewer);
        (uint32 active, uint32 validated, uint32 expired) = manager.getComplianceDashboard();
        
        assertEq(active, 2);
        assertEq(validated, 1);
        assertEq(expired, 0);
    }

    function testGetComplianceDashboardUnauthorized() public {
        vm.prank(user1);
        vm.expectRevert("Not authorized viewer");
        manager.getComplianceDashboard();
    }

    function testGetLicenseDetails() public {
        uint64 expiry = uint64(block.timestamp + 365 days);
        uint64 issuerId = 12345;
        
        vm.prank(user1);
        manager.submitLicense(
            LICENSE_ID_1,
            TYPE_BASIC,
            issuerId,
            SCOPE_READ,
            expiry,
            100
        );

        vm.prank(user1);
        (
            uint32 licenseType,
            uint64 issuer,
            uint32 scope,
            uint64 licenseExpiry,
            uint32 conditions,
            address licenseOwner,
            MockLicenseManager.ValidationStatus status
        ) = manager.getLicenseDetails(LICENSE_ID_1);

        assertEq(licenseType, TYPE_BASIC);
        assertEq(issuer, issuerId);
        assertEq(scope, SCOPE_READ);
        assertEq(licenseExpiry, expiry);
        assertEq(conditions, 100);
        assertEq(licenseOwner, user1);
        assertEq(uint(status), uint(MockLicenseManager.ValidationStatus.Pending));
    }

    function testGetLicenseDetailsUnauthorized() public {
        uint64 expiry = uint64(block.timestamp + 365 days);
        
        vm.prank(user1);
        manager.submitLicense(
            LICENSE_ID_1,
            TYPE_BASIC,
            12345,
            SCOPE_READ,
            expiry,
            0
        );

        vm.prank(user2);
        vm.expectRevert("Not authorized");
        manager.getLicenseDetails(LICENSE_ID_1);
    }

    function testShareLicenseData() public {
        uint64 expiry = uint64(block.timestamp + 365 days);
        
        vm.prank(user1);
        manager.submitLicense(
            LICENSE_ID_1,
            TYPE_BASIC,
            12345,
            SCOPE_READ,
            expiry,
            0
        );

        vm.prank(user1);
        manager.shareLicenseData(LICENSE_ID_1, user2);
    }

    function testShareLicenseDataNotOwner() public {
        uint64 expiry = uint64(block.timestamp + 365 days);
        
        vm.prank(user1);
        manager.submitLicense(
            LICENSE_ID_1,
            TYPE_BASIC,
            12345,
            SCOPE_READ,
            expiry,
            0
        );

        vm.prank(user2);
        vm.expectRevert("Not license owner");
        manager.shareLicenseData(LICENSE_ID_1, viewer);
    }

    function testDeactivatePolicy() public {
        uint64 minimumExpiry = uint64(block.timestamp + 30 days);
        
        manager.createPolicy(
            POLICY_ID_1,
            TYPE_BASIC,
            minimumExpiry,
            SCOPE_READ
        );

        assertTrue(manager.policyActive(POLICY_ID_1));

        manager.deactivatePolicy(POLICY_ID_1);
        assertFalse(manager.policyActive(POLICY_ID_1));
    }

    function testComplexScopeValidation() public {
        // Create a license with READ, WRITE, and EXECUTE permissions
        uint64 expiry = uint64(block.timestamp + 365 days);
        vm.prank(user1);
        manager.submitLicense(
            LICENSE_ID_1,
            TYPE_ENTERPRISE,
            12345,
            SCOPE_READ | SCOPE_WRITE | SCOPE_EXECUTE,
            expiry,
            0
        );

        // Create a policy requiring READ and EXECUTE
        uint64 minimumExpiry = uint64(block.timestamp + 30 days);
        manager.createPolicy(
            POLICY_ID_1,
            TYPE_ENTERPRISE,
            minimumExpiry,
            SCOPE_READ | SCOPE_EXECUTE
        );

        // Should validate successfully
        manager.validateLicense(LICENSE_ID_1, POLICY_ID_1);

        vm.prank(user1);
        MockLicenseManager.ValidationStatus status = manager.getValidationStatus(LICENSE_ID_1);
        assertEq(uint(status), uint(MockLicenseManager.ValidationStatus.Valid));
    }
}

