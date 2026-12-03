module cti_project::cti_project {
    use std::string::String;
    use sui::clock::Clock;
    use sui::dynamic_field as df;
    use sui::table::{Self, Table};

    public struct Request has store {
        consumer: address,
        counter: u64,
        timestamps: vector<u64>
    }

    public struct Cti has key, store {
        id: UID,
        producer: address,
        cti_content: String,
        cti_tier: u8,
        timestamp: u64,
        requests: Table<address, Request>
    }

    public struct CtiCollection has key {
        id: UID,
        producers: vector<address>,
        cti_count: u64,
        manager: address
    }

    public struct Manager has key {
        id: UID,
        manager: address
    }

    // runs once, automatically, during 'sui client publish'
    fun init(ctx: &mut TxContext) {
        let publisher = Manager {
            id: object::new(ctx),
            manager: ctx.sender() // the publisher == the manager
        };

        transfer::freeze_object(publisher);
    }

    // Manager Initialization functions

    public fun create_cti_collection(info: &Manager, ctx: &mut TxContext) {
        assert!(ctx.sender() == info.manager);

        let collection = CtiCollection {
            id: object::new(ctx),
            producers: vector[],
            cti_count: 0,
            manager: info.manager
        };

        transfer::share_object(collection);
    }

    public fun enter_producer(
        collection: &mut CtiCollection, 
        producer: address, 
        ctx: &TxContext) {
            assert!(ctx.sender() == collection.manager);
            assert!(!collection.producers.contains(&producer));

            collection.producers.push_back(producer);
    }
}
