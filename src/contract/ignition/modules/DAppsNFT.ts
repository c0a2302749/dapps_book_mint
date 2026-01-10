import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";


const DAppsNftModule = buildModule("DAppsNFTModule", (m) => {
    const defaultAdmin = m.getParameter("admin");
    const pauser = m.getParameter("pauser");
    const minter = m.getParameter("minter");

    if (!defaultAdmin) {
        throw new Error("admin parameter is required");
    }
    if (!pauser) {
        throw new Error("pauser parameter is required");
    }
    if (!minter) {
        throw new Error("minter parameter is required");
    }

    const dAppsNft = m.contract("DAppsNft", [defaultAdmin, pauser, minter]);

    return { dAppsNft };
});

export default DAppsNftModule;
