import { LAMPORTS_PER_SOL } from '@solana/web3.js';
import { FungibleToken } from '../models/helius';


export interface Holder {
  owner: string;
  balance: number;
  classification?: string; // optional, assigned later
}

interface MintInfo {
  mint: string;
  decimals: number;
  supply: bigint;
  isInitialized: boolean;
  freezeAuthority: string;
  mintAuthority: string;
}

type HeliusMethod =
  | 'searchAssets'
  | 'getBalance'
  | 'getTokenAccounts'
  | 'getAccountInfo'
  | 'getMultipleAccounts'
  | 'getTokenLargestAccounts'
  | 'getRecentBlockhash';


const fetchHelius = async (method: HeliusMethod, params: any) => {
  try {
    const RPC_URL = process.env.HELIUS_RPC;
    if(!RPC_URL){
        throw new Error('RPC missing');
    }
    const response = await fetch(RPC_URL, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        jsonrpc: '2.0',
        id: 'request-id',
        method: method,
        params: params, // some methods require objects, some require arrays
      }),
    });

    // Check for rate limiting response
    if (response.status === 429) {
      throw new Error('RATE_LIMIT_EXCEEDED');
    }

    if (!response.ok) {
      throw new Error(
        `Helius API error: ${response.status} ${response.statusText}`,
      );
    }

    const data = await response.json() as any;
    if (data.error) {
      throw new Error(
        `Helius API error: ${data.error.message || JSON.stringify(data.error)}`,
      );
    }

    return data;
  } catch (error) {
    if (error instanceof Error && error.message === 'RATE_LIMIT_EXCEEDED') {
      return {
        status: 429,
        error: 'Helius API request failed: Too many requests',
      };
    }
    if (error instanceof Error) {
      throw new Error(`Helius API request failed: ${error.message}`);
    }
    throw new Error('Helius API request failed with unknown error');
  }
};

export const getBalance: (walletAddress: string) => Promise<number> = async (
  walletAddress: string,
) => {
  const data = await fetchHelius('getBalance', [walletAddress]);
  return Number((data as any).result.balance) / LAMPORTS_PER_SOL;
};

export const searchWalletAssets: (walletAddress: string) => Promise<{
  fungibleTokens: FungibleToken[];
}> = async (ownerAddress: string) => {
  try {
    const data = await fetchHelius('searchAssets', {
      ownerAddress: ownerAddress,
      tokenType: 'all',
      displayOptions: {
        showNativeBalance: true,
        showInscription: false,
        showCollectionMetadata: false,
      },
    });

    if (!data.result?.items) {
      throw new Error('Invalid response format from Helius API');
    }

    const items: (FungibleToken)[] = data.result.items;

    // Split the items into fungible and non-fungible tokens
    let fungibleTokens: FungibleToken[] = items.filter(
      (item): item is FungibleToken =>
        item.interface === 'FungibleToken' ||
        item.interface === 'FungibleAsset',
    );

    // Hardcoding the image for USDC
// Only include relevant fields to strictly match FungibleToken
    fungibleTokens = fungibleTokens.map((item) => {
        if (item.id === 'EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v') {
            return {
                interface: item.interface,
                id: item.id,
                content: {
                    ...item.content,
                    files: [
                        {
                        uri: 'https://raw.githubusercontent.com/solana-labs/token-list/main/assets/mainnet/EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v/logo.png',
                        cdn_uri: '',
                        mime: 'image/png',
                        },
                    ],
                    links: {
                        image: 'https://raw.githubusercontent.com/solana-labs/token-list/main/assets/mainnet/EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v/logo.png',
                    },
                },
                token_info: item.token_info || {
                    price_info: {
                        price_per_token: 0,
                        total_price: 0,
                        currency: '$',
                    },
                },
            };
        }
        else if (item.id === 'bSo13r4TkiE4KumL71LsHTPpL2euBYLFx6h9HP3piy1') {
            return {
                interface: item.interface,
                id: item.id,
                content: {
                ...item.content,
                files: [
                    {
                    uri: 'https://raw.githubusercontent.com/solana-labs/token-list/main/assets/mainnet/bSo13r4TkiE4KumL71LsHTPpL2euBYLFx6h9HP3piy1/logo.png',
                    cdn_uri: '',
                    mime: 'image/png',
                    },
                ],
                links: {
                    image: 'https://raw.githubusercontent.com/solana-labs/token-list/main/assets/mainnet/bSo13r4TkiE4KumL71LsHTPpL2euBYLFx6h9HP3piy1/logo.png',
                },
                },
                token_info: item.token_info || {
                price_info: {
                    price_per_token: 0,
                    total_price: 0,
                    currency: '$',
                },
                },
            };
        }
        
        return {
            interface: item.interface,
            id: item.id,
            content: item.content,
            token_info: {
                ...item.token_info, 
                price_info: item.token_info.price_info || { price_per_token: 0, total_price: 0, currency: '$', }
            },
        };
    });  

    // Calculate SOL balance from lamports
    const solBalance = data.result.nativeBalance.lamports;

    // Create SOL token object
    const solToken = {
      interface: 'FungibleAsset',
      id: 'So11111111111111111111111111111111111111112', // Mint address as ID
      content: {
        $schema: 'https://schema.metaplex.com/nft1.0.json',
        json_uri: '',
        files: [
          {
            uri: 'https://raw.githubusercontent.com/solana-labs/token-list/main/assets/mainnet/So11111111111111111111111111111111111111112/logo.png',
            cdn_uri: '',
            mime: 'image/png',
          },
        ],
        metadata: {
          description: 'Solana Token',
          name: 'Wrapped SOL',
          symbol: 'SOL',
          token_standard: 'Native Token',
        },
        links: {
          image:
            'https://raw.githubusercontent.com/solana-labs/token-list/main/assets/mainnet/So11111111111111111111111111111111111111112/logo.png',
        },
      },
      token_info: {
        symbol: 'SOL',
        balance: solBalance,
        supply: 0,
        decimals: 9,
        token_program: '',
        associated_token_address: '',
        price_info: {
          price_per_token: data.result.nativeBalance.price_per_sol,
          total_price: data.result.nativeBalance.total_price,
          currency: '',
        },
      },
    };

    // Add SOL token to the tokens array
    fungibleTokens.push(solToken);

    return { fungibleTokens };
  } catch (error) {
    if (error instanceof Error) {
      throw new Error(`Failed to search wallet assets: ${error.message}`);
    }
    throw new Error('Failed to search wallet assets with unknown error');
  }
};

export async function getMintAccountInfo(mint: string): Promise<MintInfo> {
  const data = await fetchHelius('getAccountInfo', [
    mint,
    { encoding: 'jsonParsed' },
  ]);

  if (!data.result || !data.result.value) {
    throw new Error(`No account info found for mint: ${mint}`);
  }

  const value = data.result.value;
  if (!value.data || !value.data.parsed || value.data.parsed.type !== 'mint') {
    throw new Error(`Account is not a valid SPL mint: ${mint}`);
  }

  const info = value.data.parsed.info;
  return {
    mint,
    decimals: info.decimals,
    supply: BigInt(info.supply),
    isInitialized: info.isInitialized,
    freezeAuthority: info.freezeAuthority,
    mintAuthority: info.mintAuthority,
  };
}

/**
 * Fetches all holders for a given mint (via "getTokenAccounts"),
 * returning a Map of `address -> Holder`.
 */
export async function getTokenHolders(
  mintInfo: MintInfo,
): Promise<Map<string, Holder>> {
  let page = 1;
  const holderMap = new Map<string, Holder>();

  while (page <= 100) {
    const data = await fetchHelius('getTokenAccounts', {
      page,
      limit: 1000,
      displayOptions: {},
      mint: mintInfo.mint,
    });

    if (!data.result || data.result.token_accounts.length === 0) {
      break; // no more results
    }

    data.result.token_accounts.forEach((account: any) => {
      const owner = account.owner;
      const balanceRaw = BigInt(account.amount || '0');
      const balance = Number(balanceRaw) / 10 ** mintInfo.decimals;

      if (holderMap.has(owner)) {
        const h = holderMap.get(owner)!;
        h.balance += balance;
      } else {
        holderMap.set(owner, {
          owner,
          balance: balance,
        });
      }
    });

    page++;
  }

  return holderMap;
}

export const getTokenAccountInfo = async (address: string) => {
  const data = await fetchHelius('getAccountInfo', [
    address,
    { encoding: 'jsonParsed' },
  ]);
  return data.result.value;
};

export async function getTopTokenHolders(
  mintInfo: MintInfo,
): Promise<Map<string, Holder>> {
  const data = await fetchHelius('getTokenLargestAccounts', [mintInfo.mint]);

  if (!data.result || data.result.value.length === 0) {
    throw new Error('No token holders found');
  }
  const tokenAccountAddresses = data.result.value.map((a: any) => a.address);

  const holderMap = new Map<string, Holder>();
  const tokenAccountsResponse = await getMultipleAccountsInfoHelius(
    tokenAccountAddresses,
  );

  const tokenAccounts = tokenAccountsResponse?.result?.value;
  if (!tokenAccounts || !Array.isArray(tokenAccounts)) {
    return holderMap;
  }
  for (const tokenAccount of tokenAccounts) {
    const balance = tokenAccount.data.parsed.info.tokenAmount.uiAmount;
    const owner = tokenAccount.data.parsed.info.owner;
    if (holderMap.has(owner)) {
      const h = holderMap.get(owner)!;
      h.balance += balance;
    } else {
      holderMap.set(owner, {
        owner: owner,
        balance: balance,
      });
    }
  }

  return holderMap;
}

/**
 * Fetches total number of holders returns -1 if there are more than 50k holders
 */
export async function getTokenHolderCount(mintInfo: MintInfo): Promise<number> {
  const PAGE_SIZE = 1000;
  let page = 1;
  const allOwners = new Set();

  while (page <= 100) {
    const data = await fetchHelius('getTokenAccounts', {
      page,
      limit: 1000,
      displayOptions: {},
      mint: mintInfo.mint,
    });

    if (!data.result || data.result.token_accounts.length === 0) {
      break;
    }

    data.result.token_accounts.forEach((account: any) =>
      allOwners.add(account.owner),
    );

    if (data.result.token_accounts.length < PAGE_SIZE) {
      break;
    }

    page++;
  }
  if (allOwners.size > 50000) {
    return -1;
  }
  return allOwners.size;
}

/**
 * Use "getMultipleAccounts" in a single RPC call for a list of addresses
 */
async function getMultipleAccountsInfoHelius(addresses: string[]) {
  return await fetchHelius('getMultipleAccounts', [
    addresses,
    { encoding: 'jsonParsed' },
  ]);
}

export async function getRecentBlockhash(){
  return await fetchHelius('getRecentBlockhash', []) as { result: { value: { blockhash: string } } };
}
