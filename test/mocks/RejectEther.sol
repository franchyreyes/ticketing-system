// SPDX-License-Identifier: GPL-3.0

pragma solidity 0.8.30;

contract RejectEther {
    // No tiene receive() ni fallback() payable, por lo que cualquier envío de ETH falla.
}
