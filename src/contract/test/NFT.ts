//https://hardhat.org/docs/guides/testing/using-ethers
import hre from "hardhat";
import { expect } from "chai";

const { ethers, networkHelpers } = await hre.network.connect();

describe("DAppsNft", function () {
	let DAppsNft: any;
	let dAppsNft: any;
	let owner: any;
	let pauser: any;
	let minter: any;
	let other: any;

	beforeEach(async function () {
		[owner, pauser, minter, other] = await ethers.getSigners();
		DAppsNft = await ethers.getContractFactory("DAppsNft");
		dAppsNft = await DAppsNft.deploy(owner.address, pauser.address, minter.address);
		await dAppsNft.waitForDeployment();
	});

	it("ロールが正しく付与される", async function () {
		expect(await dAppsNft.hasRole(await dAppsNft.DEFAULT_ADMIN_ROLE(), owner.address)).to.be.true;
		expect(await dAppsNft.hasRole(await dAppsNft.PAUSER_ROLE(), pauser.address)).to.be.true;
		expect(await dAppsNft.hasRole(await dAppsNft.MINTER_ROLE(), minter.address)).to.be.true;
	});

	it("MINTER_ROLEでNFTをミントできる", async function () {
		const uri = "ipfs://testuri";
		await expect(dAppsNft.connect(minter).safeMint(other.address, uri)).to.emit(dAppsNft, "Transfer");
		expect(await dAppsNft.ownerOf(0)).to.equal(other.address);
		expect(await dAppsNft.tokenURI(0)).to.equal(uri);
	});

	it("MINTER_ROLE以外はミントできない", async function () {
		await expect(dAppsNft.connect(other).safeMint(other.address, "ipfs://fail")).to.be.revertedWithCustomError(dAppsNft, "AccessControlUnauthorizedAccount");
	});

	it("PAUSER_ROLEでpause/unpauseできる", async function () {
		await expect(dAppsNft.connect(pauser).pause()).to.emit(dAppsNft, "Paused");
		await expect(dAppsNft.connect(pauser).unpause()).to.emit(dAppsNft, "Unpaused");
	});

	it("PAUSE中はミントできない", async function () {
		await dAppsNft.connect(pauser).pause();
		await expect(dAppsNft.connect(minter).safeMint(other.address, "ipfs://fail")).to.be.revertedWithCustomError(dAppsNft, "EnforcedPause");
	});

	it("NFTをバーンできる", async function () {
		await dAppsNft.connect(minter).safeMint(other.address, "ipfs://burn");
		await expect(dAppsNft.connect(other).burn(0)).to.emit(dAppsNft, "Transfer");
		await expect(dAppsNft.ownerOf(0)).to.be.revertedWithCustomError(dAppsNft, "ERC721NonexistentToken");
	});

	it("supportsInterfaceが正しく動作する", async function () {
		// ERC721, AccessControl, ERC721URIStorageのinterfaceIdを確認
		expect(await dAppsNft.supportsInterface("0x80ac58cd")).to.be.true; // ERC721
		expect(await dAppsNft.supportsInterface("0x7965db0b")).to.be.true; // AccessControl (OpenZeppelin v5)
	});
});
