module MyModule::TokenSwap {
    use aptos_framework::signer;
    use aptos_framework::coin;
    use aptos_framework::aptos_coin::AptosCoin;
    
    /// Struct representing a simple token swap pool.
    struct SwapPool has store, key {
        apt_balance: u64,        // APT tokens held in pool
        token_balance: u64,      // Other tokens held in pool  
        exchange_rate: u64,      // Fixed rate: tokens per APT
    }
    
    /// Function to create a swap pool with initial liquidity.
    public fun create_pool(
        owner: &signer, 
        initial_apt: u64, 
        initial_tokens: u64, 
        rate: u64
    ) {
        let pool = SwapPool {
            apt_balance: initial_apt,
            token_balance: initial_tokens,
            exchange_rate: rate,
        };
        
        // Withdraw APT from owner to initialize pool
        let apt_coins = coin::withdraw<AptosCoin>(owner, initial_apt);
        coin::deposit<AptosCoin>(signer::address_of(owner), apt_coins);
        
        move_to(owner, pool);
    }
    
    /// Function to swap APT tokens for other tokens.
    public fun swap_apt_to_tokens(
        user: &signer, 
        pool_address: address, 
        apt_amount: u64
    ) acquires SwapPool {
        let pool = borrow_global_mut<SwapPool>(pool_address);
        
        // Calculate tokens to give based on exchange rate
        let tokens_out = apt_amount * pool.exchange_rate;
        
        // Verify pool has enough tokens
        assert!(pool.token_balance >= tokens_out, 1);
        
        // Transfer APT from user to pool owner
        let user_apt = coin::withdraw<AptosCoin>(user, apt_amount);
        coin::deposit<AptosCoin>(pool_address, user_apt);
        
        // Update pool state (simplified - tokens distributed separately)
        pool.apt_balance = pool.apt_balance + apt_amount;
        pool.token_balance = pool.token_balance - tokens_out;
    }
}