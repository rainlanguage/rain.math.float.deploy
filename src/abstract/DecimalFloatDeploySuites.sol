// SPDX-License-Identifier: LicenseRef-DCL-1.0
// SPDX-FileCopyrightText: Copyright (c) 2020 Rain Open Source Software Ltd
pragma solidity ^0.8.25;

import {
    DeployCandidate,
    DeployDeclaration,
    DeployDependency,
    DeploySuite,
    RainDeploySuitesBase
} from "./RainDeploySuitesBase.sol";
import {
    CREATION_CODE as DECIMAL_FLOAT_CREATION_CODE_CANDIDATE,
    RUNTIME_CODE as DECIMAL_FLOAT_RUNTIME_CODE_CANDIDATE
} from "../generated/candidate/DecimalFloat.sol";
import {LibRainDeploy} from "rain-deploy-0.1.46/src/lib/LibRainDeploy.sol";
import {LibRainDeployDeclaration} from "rain-deploy-0.1.46/src/lib/LibRainDeployDeclaration.sol";
import {LibRainDeploySnapshot, UnreleasableVersion} from "rain-deploy-0.1.46/src/lib/LibRainDeploySnapshot.sol";
import {LibRainDeployZoltuMechanism} from "rain-deploy-0.1.46/src/lib/LibRainDeployZoltuMechanism.sol";
import {StdConstants} from "forge-std-1.17.0/src/StdConstants.sol";
import {LibDecimalFloatDeploy} from "../lib/deploy/LibDecimalFloatDeploy.sol";
import {LibReleasedSuites} from "../lib/LibReleasedSuites.sol";

/// @title DecimalFloatDeploySuites
/// @notice Everything this repo deploys, declared ONCE: the hand-written
/// `decimal-float` candidate below — the key `Manual sol artifacts`
/// dispatches — and the released side read from the generated
/// `LibReleasedSuites`, which `script/Build.sol` emits from the frozen record.
///
/// The released side includes the released `log-tables` suites frozen by the
/// releases that shipped them. No candidate declares log tables: the current
/// `rain-math-float` computes logarithms without them, so a new release
/// freezes `DecimalFloat` alone.
///
/// It lives in `src/` rather than `test/` because `.soldeerignore` excludes
/// `test/` from the published package, and in a deploy repo the deployment
/// process is the product.
abstract contract DecimalFloatDeploySuites is RainDeploySuitesBase {
    /// @inheritdoc RainDeploySuitesBase
    /// @dev The releases pass through `narrowReleasedNetworks` first, so only
    /// the releases cut after `zerog` joined are required on `zerog`.
    function declaration() internal view override returns (DeployDeclaration memory) {
        DeployDeclaration memory declared;
        LibRainDeployDeclaration.extend(declared);
        LibRainDeployZoltuMechanism.extend(declared);
        LibRainDeployDeclaration.addReleased(declared, narrowReleasedNetworks(LibReleasedSuites.releasedSuites()));
        DeployCandidate[] memory candidates = new DeployCandidate[](1);
        candidates[0] = decimalFloatCandidate();
        LibRainDeployDeclaration.addCandidates(declared, candidates);
        return declared;
    }

    /// The newest release cut before `zerog` joined the roster. It and every
    /// release before it are required only on `networksBeforeZerog()`. A
    /// release cut after it is required on `zerog`, so before that cut every
    /// suite it freezes MUST be live on `zerog`.
    string constant LAST_RELEASE_BEFORE_ZEROG = "0_1_13";

    /// The roster the releases up to `LAST_RELEASE_BEFORE_ZEROG` were cut and
    /// deployed for. Frozen: a network added to the catalogue later does not
    /// join it.
    /// @return The network names.
    function networksBeforeZerog() internal pure returns (string[] memory) {
        string[] memory networks = new string[](9);
        networks[0] = LibRainDeploy.ARBITRUM_ONE;
        networks[1] = LibRainDeploy.BASE;
        networks[2] = LibRainDeploy.BASE_SEPOLIA;
        networks[3] = LibRainDeploy.BSC;
        networks[4] = LibRainDeploy.ETHEREUM;
        networks[5] = LibRainDeploy.FLARE;
        networks[6] = LibRainDeploy.HYPEREVM;
        networks[7] = LibRainDeploy.POLYGON;
        networks[8] = LibRainDeploy.ROBINHOOD;
        return networks;
    }

    /// Sets the networks of each release `releasedBeforeZerog` selects to
    /// `networksBeforeZerog()`, and leaves every other release to the
    /// declaration's networks.
    /// @param released The releases, mutated.
    /// @return `released`.
    function narrowReleasedNetworks(DeploySuite[] memory released) internal pure returns (DeploySuite[] memory) {
        for (uint256 i = 0; i < released.length; i++) {
            if (releasedBeforeZerog(released[i].suite)) {
                released[i].networks = networksBeforeZerog();
            }
        }
        return released;
    }

    /// Whether a suite key's tag is at or before `LAST_RELEASE_BEFORE_ZEROG`,
    /// ordered by `LibRainDeploySnapshot.tagPrecedes`. A key with no tag is
    /// not, and a tag that is not `LibRainDeploySnapshot.isTag` is refused.
    /// @param suite The suite key.
    /// @return True if the release is not required on `zerog`.
    function releasedBeforeZerog(string memory suite) internal pure returns (bool) {
        bytes memory key = bytes(suite);
        uint256 start = bytes(suiteKeyName(suite)).length + 1;
        if (start > key.length) {
            return false;
        }
        bytes memory tag = new bytes(key.length - start);
        for (uint256 i = 0; i < tag.length; i++) {
            tag[i] = key[start + i];
        }
        if (!LibRainDeploySnapshot.isTag(string(tag))) {
            revert UnreleasableVersion(string(tag));
        }
        return !LibRainDeploySnapshot.tagPrecedes(StdConstants.VM, LAST_RELEASE_BEFORE_ZEROG, string(tag));
    }

    /// This repo's rolling `DecimalFloat` candidate. Named rather than reached
    /// by index into `declaration().candidates`, because `script/Build.sol` emits the
    /// released-suites lib from THIS candidate specifically, and naming it
    /// keeps the suite key, the artifact path and the dependency list spelled
    /// once.
    ///
    /// `DecimalFloat` reads no other contract, so it has no dependency that
    /// must already be deployed.
    /// @return The candidate.
    function decimalFloatCandidate() internal pure returns (DeployCandidate memory) {
        return DeployCandidate({
            snapshot: DeploySuite({
                suite: "decimal-float",
                creationCode: DECIMAL_FLOAT_CREATION_CODE_CANDIDATE,
                storedDeployedAddress: LibDecimalFloatDeploy.ZOLTU_DEPLOYED_DECIMAL_FLOAT_ADDRESS,
                storedBytecodeHash: LibDecimalFloatDeploy.DECIMAL_FLOAT_CONTRACT_HASH,
                storedRuntimeCode: DECIMAL_FLOAT_RUNTIME_CODE_CANDIDATE,
                artifactPath: "src/concrete/DecimalFloat.sol:DecimalFloat",
                dependencies: new DeployDependency[](0),
                mechanismData: LibRainDeployZoltuMechanism.mechanismData(),
                networks: new string[](0),
                describedByMeta: ""
            }),
            unanchorableReason: ""
        });
    }

    /// The template the released `log-tables` entries take their key and
    /// artifact path from. Those releases were cut while this repo still
    /// generated the tables; their address, code and dependencies are read from
    /// each release's frozen `src/generated/<tag>/LogTables.sol`, and only the
    /// key and artifact path come from here. The artifact path is the one
    /// those releases were cut with: the tables were a data contract that no
    /// compiler produces, so no current source anchors them.
    /// @return The template.
    function releasedLogTablesTemplate() internal pure returns (DeploySuite memory) {
        return DeploySuite({
            suite: "log-tables",
            creationCode: "",
            storedDeployedAddress: address(0),
            storedBytecodeHash: bytes32(0),
            storedRuntimeCode: "",
            artifactPath: "src/generated/LogTables.bytes.sol:LogTables",
            dependencies: new DeployDependency[](0),
            mechanismData: LibRainDeployZoltuMechanism.mechanismData(),
            networks: new string[](0),
            describedByMeta: ""
        });
    }
}
