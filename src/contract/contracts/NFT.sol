// SPDX-License-Identifier: MIT
// Compatible with OpenZeppelin Contracts ^5.5.0
pragma solidity ^0.8.27;

/**
 * 必要となるライブラリーのインポート
 * AccessControl: アクセス制御を提供
 * ERC721: ERC721トークン標準の基本実装
 * ERC721Burnable: トークンのバーン（焼却）機能を提供
 * ERC721Pausable: トークンの一時停止機能を提供
 * ERC721URIStorage: トークンURIのストレージ管理を提供
 */
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {ERC721Burnable} from "@openzeppelin/contracts/token/ERC721/extensions/ERC721Burnable.sol";
import {ERC721Pausable} from "@openzeppelin/contracts/token/ERC721/extensions/ERC721Pausable.sol";
import {ERC721URIStorage} from "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";

/**
 * @title DAppsNft
 * @dev OpenZeppelin v5を使用した多機能NFTコントラクト。
 *
 * 主な機能:
 * - 役割管理 (Admin, Minter, Pauser)
 * - メタデータURIの個別設定
 * - 緊急停止機能
 * - トークン焼却機能
 */

contract DAppsNft is
    ERC721,
    ERC721URIStorage,
    ERC721Pausable,
    AccessControl,
    ERC721Burnable
{
    /**
     * ロール（役割）の識別子を定義します。
     * - PAUSER_ROLE: トークンの一時停止と再開を行う権限
     * - MINTER_ROLE: 新しいトークンを発行する権限
     */
    bytes32 public constant PAUSER_ROLE = keccak256("PAUSER_ROLE");
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");
    //次に発行されるトークンのIDを保持するカウンター変数
    uint256 private _nextTokenId;

    /**
     * @dev コントラクタ
     * @param defaultAdmin デフォルトの管理者アドレス
     * @param pauser トークンの一時停止と再開を行うアドレス
     * @param minter 新しいトークンを発行するアドレス
     *
     * コントラクタでは、各役割を指定されたアドレスに付与します。
     */
    constructor(
        address defaultAdmin,
        address pauser,
        address minter
    ) ERC721("DAppsNft", "DNFT") {
        /**
         * 指定されたアドレスに対して、それぞれのロール（役割）を付与します。z
         */
        _grantRole(DEFAULT_ADMIN_ROLE, defaultAdmin);
        _grantRole(PAUSER_ROLE, pauser);
        _grantRole(MINTER_ROLE, minter);
    }

    /**
     * @dev コントラクトを一時停止状態に。
     * 停止中はトークンの転送やミントができなくなる。
     *
     * 要件:
     * - 呼び出し元が `PAUSER_ROLE` を持っている必要がある。
     */
    function pause() public onlyRole(PAUSER_ROLE) {
        _pause();
    }

    /**
     * @dev トークンの一時停止を解除する関数
     * この関数はPAUSER_ROLEを持つアカウントのみが呼び出すことができる。
     */
    function unpause() public onlyRole(PAUSER_ROLE) {
        _unpause();
    }

    /**
     * @dev 新しいNFTを安全に発行（ミント）し、URIを設定。
     *
     * @param to 発行されたNFTを受け取るアドレス
     * @param uri トークンに関連付けられるメタデータURI（ipfs://... など）
     * @return tokenId 発行されたトークンのID
     *
     * 要件:
     * - 呼び出し元が `MINTER_ROLE` を持っている必要がある。
     */
    function safeMint(
        address to,
        string memory uri
    ) public onlyRole(MINTER_ROLE) returns (uint256) {
        /**
         * 現在のトークンIDを取得し、カウンターをインクリメント（+1）します。
         * その後、安全なミント処理を実行し、URIをセットします。
         */

        uint256 tokenId = _nextTokenId++;
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, uri);
        return tokenId;
    }

    // The following functions are overrides required by Solidity.
    /**
     * -------------------------------------------------------------
     * オーバーライド関数 (Overrides)
     * 以下の関数はSolidityの仕様上、親コントラクト間の機能競合を
     * 解消するためにオーバーライド（上書き定義）が必要。
     * -------------------------------------------------------------
     */

    /**
     * @dev トークン転送時にフックされる更新関数
     * ERC721標準機能と、Pausable（停止機能）の両方のロジックを統合
     *
     * @param to 転送先アドレス
     * @param tokenId 対象トークンID
     * @param auth 承認されたアドレス
     */
    function _update(
        address to,
        uint256 tokenId,
        address auth
    ) internal override(ERC721, ERC721Pausable) returns (address) {
        return super._update(to, tokenId, auth);
    }

    /**
     * @dev トークンURIを取得する関数
     * ERC721標準機能と、URIStorage（保存機能）の両方のロジックを統合。
     *
     * @param tokenId 対象トークンID
     */
    function tokenURI(
        uint256 tokenId
    ) public view override(ERC721, ERC721URIStorage) returns (string memory) {
        return super.tokenURI(tokenId);
    }

    /**
     * @dev コントラクトがサポートしているインターフェースIDを確認する関数
     * 複数の親コントラクトがこの関数を持っているため、すべてを列挙して統合。
     *
     * @param interfaceId 確認したいインターフェースID
     * @return bool サポートしている場合はtrue
     */
    function supportsInterface(
        bytes4 interfaceId
    )
        public
        view
        override(ERC721, ERC721URIStorage, AccessControl)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}
