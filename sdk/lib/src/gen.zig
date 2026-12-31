//! Auto-generated from the Dagger introspection schema.
//! DO NOT EDIT — regenerate with `zig build codegen`.

const std = @import("std");
const qb = @import("querybuilder.zig");
const gql = @import("core/graphql_client.zig");
const Selection = qb.Selection;
const GraphQLClient = gql.GraphQLClient;

// ── execution helpers ────────────────────────────────────────────────

/// Walk the GraphQL `data` payload down its single-key object chain to
/// the terminal JSON value (generated methods select exactly one field
/// per level).
fn walkLeaf(v: std.json.Value) ?std.json.Value {
    return switch (v) {
        .object => |o| blk: {
            if (o.count() != 1) break :blk null;
            var it = o.iterator();
            const entry = it.next() orelse break :blk null;
            break :blk walkLeaf(entry.value_ptr.*);
        },
        else => v,
    };
}

/// Execute `sel` and decode the leaf into `T`. Caller owns the result
/// via `allocator`. For `T == void` the response is validated only to
/// the transport layer and then discarded.
fn executeLeaf(
    comptime T: type,
    allocator: std.mem.Allocator,
    sel: *const Selection,
    client: *GraphQLClient,
) !T {
    const query_str = try sel.build(allocator);
    defer allocator.free(query_str);

    const body = try client.query(query_str);
    defer allocator.free(body);

    if (T == void) return;

    const parsed = std.json.parseFromSlice(std.json.Value, allocator, body, .{}) catch
        return error.MalformedResponse;
    defer parsed.deinit();

    const root = parsed.value.object.get("data") orelse return error.InvalidEnvelope;
    const leaf = walkLeaf(root) orelse return error.InvalidEnvelope;
    return std.json.parseFromValueLeaky(T, allocator, leaf, .{
        .ignore_unknown_fields = true,
        .allocate = .alloc_always,
    }) catch return error.MalformedResponse;
}

/// Execute `sel`, expecting a leaf of the form `[{id: "..."}, ...]`.
/// The caller is responsible for selecting the `id` subfield.
fn executeIdList(
    allocator: std.mem.Allocator,
    sel: *const Selection,
    client: *GraphQLClient,
) ![][]const u8 {
    const query_str = try sel.build(allocator);
    defer allocator.free(query_str);

    const body = try client.query(query_str);
    defer allocator.free(body);

    const parsed = std.json.parseFromSlice(std.json.Value, allocator, body, .{}) catch
        return error.MalformedResponse;
    defer parsed.deinit();

    const root = parsed.value.object.get("data") orelse return error.InvalidEnvelope;
    const leaf = walkLeaf(root) orelse return error.InvalidEnvelope;
    if (leaf != .array) return error.InvalidEnvelope;

    var out: std.ArrayList([]const u8) = .empty;
    errdefer {
        for (out.items) |s| allocator.free(s);
        out.deinit(allocator);
    }
    for (leaf.array.items) |item| {
        if (item != .object) return error.InvalidEnvelope;
        const idv = item.object.get("id") orelse return error.InvalidEnvelope;
        if (idv != .string) return error.InvalidEnvelope;
        try out.ensureUnusedCapacity(allocator, 1);
        out.appendAssumeCapacity(try allocator.dupe(u8, idv.string));
    }
    return out.toOwnedSlice(allocator);
}

fn freeStrings(allocator: std.mem.Allocator, strings: []const []const u8) void {
    for (strings) |s| allocator.free(s);
    allocator.free(strings);
}

/// Rebuild a typed object handle from an engine ID via the modern
/// `node(id:)` loader scoped by an inline fragment. Copies `id` into the
/// arena; the caller keeps ownership of the original.
fn loadNode(
    comptime T: type,
    ctx: anytype,
    comptime type_name: []const u8,
    id: []const u8,
) !T {
    const s1 = try Selection.root.select(ctx.arena, "node");
    const s2 = try s1.arg(ctx.arena, "id", .{ .eager = try qb.serializeString(ctx.arena, id) });
    const s3 = try s2.selectInlineFragment(ctx.arena, type_name);
    return .{ .allocator = ctx.allocator, .arena = ctx.arena, .selection = s3, .gql = ctx.gql };
}

fn refAllDecls(comptime T: type) void {
    inline for (comptime std.meta.declarations(T)) |d| {
        const decl_name = comptime if (@hasField(@TypeOf(d), "name")) d.name else d;
        _ = &@field(T, decl_name);
        const DT = @field(T, decl_name);
        if (@TypeOf(DT) == type) {
            switch (@typeInfo(DT)) {
                .@"struct", .@"enum", .@"union" => refAllDecls(DT),
                else => {},
            }
        }
    }
}

// Compile gate: `zig build test` analyzes every generated method body.
test "all generated declarations analyze" {
    refAllDecls(@This());
}

/// An arbitrary JSON-encoded value.
/// Opaque `JSON` scalar.
pub const JSON = struct {
    value: []const u8,
    pub fn toWire(self: JSON) []const u8 { return self.value; }
    pub fn deinit(self: *JSON, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// The platform config OS and architecture in a Container.
/// 
/// The format is [os]/[platform]/[version] (e.g., "darwin/arm64/v7", "windows/amd64", "linux/arm64").
/// Opaque `Platform` scalar.
pub const Platform = struct {
    value: []const u8,
    pub fn toWire(self: Platform) []const u8 { return self.value; }
    pub fn deinit(self: *Platform, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Address`.
pub const AddressID = struct {
    value: []const u8,
    pub fn toWire(self: AddressID) []const u8 { return self.value; }
    pub fn deinit(self: *AddressID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Binding`.
pub const BindingID = struct {
    value: []const u8,
    pub fn toWire(self: BindingID) []const u8 { return self.value; }
    pub fn deinit(self: *BindingID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `CacheVolume`.
pub const CacheVolumeID = struct {
    value: []const u8,
    pub fn toWire(self: CacheVolumeID) []const u8 { return self.value; }
    pub fn deinit(self: *CacheVolumeID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Changeset`.
pub const ChangesetID = struct {
    value: []const u8,
    pub fn toWire(self: ChangesetID) []const u8 { return self.value; }
    pub fn deinit(self: *ChangesetID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Check`.
pub const CheckID = struct {
    value: []const u8,
    pub fn toWire(self: CheckID) []const u8 { return self.value; }
    pub fn deinit(self: *CheckID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `CheckGroup`.
pub const CheckGroupID = struct {
    value: []const u8,
    pub fn toWire(self: CheckGroupID) []const u8 { return self.value; }
    pub fn deinit(self: *CheckGroupID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `ClientFilesyncMirror`.
pub const ClientFilesyncMirrorID = struct {
    value: []const u8,
    pub fn toWire(self: ClientFilesyncMirrorID) []const u8 { return self.value; }
    pub fn deinit(self: *ClientFilesyncMirrorID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Cloud`.
pub const CloudID = struct {
    value: []const u8,
    pub fn toWire(self: CloudID) []const u8 { return self.value; }
    pub fn deinit(self: *CloudID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Container`.
pub const ContainerID = struct {
    value: []const u8,
    pub fn toWire(self: ContainerID) []const u8 { return self.value; }
    pub fn deinit(self: *ContainerID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `CurrentModule`.
pub const CurrentModuleID = struct {
    value: []const u8,
    pub fn toWire(self: CurrentModuleID) []const u8 { return self.value; }
    pub fn deinit(self: *CurrentModuleID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `DiffStat`.
pub const DiffStatID = struct {
    value: []const u8,
    pub fn toWire(self: DiffStatID) []const u8 { return self.value; }
    pub fn deinit(self: *DiffStatID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Directory`.
pub const DirectoryID = struct {
    value: []const u8,
    pub fn toWire(self: DirectoryID) []const u8 { return self.value; }
    pub fn deinit(self: *DirectoryID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Engine`.
pub const EngineID = struct {
    value: []const u8,
    pub fn toWire(self: EngineID) []const u8 { return self.value; }
    pub fn deinit(self: *EngineID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `EngineCache`.
pub const EngineCacheID = struct {
    value: []const u8,
    pub fn toWire(self: EngineCacheID) []const u8 { return self.value; }
    pub fn deinit(self: *EngineCacheID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `EngineCacheEntry`.
pub const EngineCacheEntryID = struct {
    value: []const u8,
    pub fn toWire(self: EngineCacheEntryID) []const u8 { return self.value; }
    pub fn deinit(self: *EngineCacheEntryID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `EngineCacheEntrySet`.
pub const EngineCacheEntrySetID = struct {
    value: []const u8,
    pub fn toWire(self: EngineCacheEntrySetID) []const u8 { return self.value; }
    pub fn deinit(self: *EngineCacheEntrySetID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `EnumTypeDef`.
pub const EnumTypeDefID = struct {
    value: []const u8,
    pub fn toWire(self: EnumTypeDefID) []const u8 { return self.value; }
    pub fn deinit(self: *EnumTypeDefID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `EnumValueTypeDef`.
pub const EnumValueTypeDefID = struct {
    value: []const u8,
    pub fn toWire(self: EnumValueTypeDefID) []const u8 { return self.value; }
    pub fn deinit(self: *EnumValueTypeDefID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Env`.
pub const EnvID = struct {
    value: []const u8,
    pub fn toWire(self: EnvID) []const u8 { return self.value; }
    pub fn deinit(self: *EnvID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `EnvFile`.
pub const EnvFileID = struct {
    value: []const u8,
    pub fn toWire(self: EnvFileID) []const u8 { return self.value; }
    pub fn deinit(self: *EnvFileID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `EnvVariable`.
pub const EnvVariableID = struct {
    value: []const u8,
    pub fn toWire(self: EnvVariableID) []const u8 { return self.value; }
    pub fn deinit(self: *EnvVariableID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Error`.
pub const ErrorID = struct {
    value: []const u8,
    pub fn toWire(self: ErrorID) []const u8 { return self.value; }
    pub fn deinit(self: *ErrorID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `ErrorValue`.
pub const ErrorValueID = struct {
    value: []const u8,
    pub fn toWire(self: ErrorValueID) []const u8 { return self.value; }
    pub fn deinit(self: *ErrorValueID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Exportable`.
pub const ExportableID = struct {
    value: []const u8,
    pub fn toWire(self: ExportableID) []const u8 { return self.value; }
    pub fn deinit(self: *ExportableID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `FieldTypeDef`.
pub const FieldTypeDefID = struct {
    value: []const u8,
    pub fn toWire(self: FieldTypeDefID) []const u8 { return self.value; }
    pub fn deinit(self: *FieldTypeDefID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `File`.
pub const FileID = struct {
    value: []const u8,
    pub fn toWire(self: FileID) []const u8 { return self.value; }
    pub fn deinit(self: *FileID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Function`.
pub const FunctionID = struct {
    value: []const u8,
    pub fn toWire(self: FunctionID) []const u8 { return self.value; }
    pub fn deinit(self: *FunctionID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `FunctionArg`.
pub const FunctionArgID = struct {
    value: []const u8,
    pub fn toWire(self: FunctionArgID) []const u8 { return self.value; }
    pub fn deinit(self: *FunctionArgID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `FunctionCall`.
pub const FunctionCallID = struct {
    value: []const u8,
    pub fn toWire(self: FunctionCallID) []const u8 { return self.value; }
    pub fn deinit(self: *FunctionCallID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `FunctionCallArgValue`.
pub const FunctionCallArgValueID = struct {
    value: []const u8,
    pub fn toWire(self: FunctionCallArgValueID) []const u8 { return self.value; }
    pub fn deinit(self: *FunctionCallArgValueID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `GeneratedCode`.
pub const GeneratedCodeID = struct {
    value: []const u8,
    pub fn toWire(self: GeneratedCodeID) []const u8 { return self.value; }
    pub fn deinit(self: *GeneratedCodeID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Generator`.
pub const GeneratorID = struct {
    value: []const u8,
    pub fn toWire(self: GeneratorID) []const u8 { return self.value; }
    pub fn deinit(self: *GeneratorID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `GeneratorGroup`.
pub const GeneratorGroupID = struct {
    value: []const u8,
    pub fn toWire(self: GeneratorGroupID) []const u8 { return self.value; }
    pub fn deinit(self: *GeneratorGroupID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `GitRef`.
pub const GitRefID = struct {
    value: []const u8,
    pub fn toWire(self: GitRefID) []const u8 { return self.value; }
    pub fn deinit(self: *GitRefID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `GitRepository`.
pub const GitRepositoryID = struct {
    value: []const u8,
    pub fn toWire(self: GitRepositoryID) []const u8 { return self.value; }
    pub fn deinit(self: *GitRepositoryID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `HTTPState`.
pub const HTTPStateID = struct {
    value: []const u8,
    pub fn toWire(self: HTTPStateID) []const u8 { return self.value; }
    pub fn deinit(self: *HTTPStateID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `HealthcheckConfig`.
pub const HealthcheckConfigID = struct {
    value: []const u8,
    pub fn toWire(self: HealthcheckConfigID) []const u8 { return self.value; }
    pub fn deinit(self: *HealthcheckConfigID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Host`.
pub const HostID = struct {
    value: []const u8,
    pub fn toWire(self: HostID) []const u8 { return self.value; }
    pub fn deinit(self: *HostID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `InputTypeDef`.
pub const InputTypeDefID = struct {
    value: []const u8,
    pub fn toWire(self: InputTypeDefID) []const u8 { return self.value; }
    pub fn deinit(self: *InputTypeDefID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `InterfaceTypeDef`.
pub const InterfaceTypeDefID = struct {
    value: []const u8,
    pub fn toWire(self: InterfaceTypeDefID) []const u8 { return self.value; }
    pub fn deinit(self: *InterfaceTypeDefID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `JSONValue`.
pub const JSONValueID = struct {
    value: []const u8,
    pub fn toWire(self: JSONValueID) []const u8 { return self.value; }
    pub fn deinit(self: *JSONValueID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `LLM`.
pub const LLMID = struct {
    value: []const u8,
    pub fn toWire(self: LLMID) []const u8 { return self.value; }
    pub fn deinit(self: *LLMID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `LLMTokenUsage`.
pub const LLMTokenUsageID = struct {
    value: []const u8,
    pub fn toWire(self: LLMTokenUsageID) []const u8 { return self.value; }
    pub fn deinit(self: *LLMTokenUsageID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Label`.
pub const LabelID = struct {
    value: []const u8,
    pub fn toWire(self: LabelID) []const u8 { return self.value; }
    pub fn deinit(self: *LabelID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `ListTypeDef`.
pub const ListTypeDefID = struct {
    value: []const u8,
    pub fn toWire(self: ListTypeDefID) []const u8 { return self.value; }
    pub fn deinit(self: *ListTypeDefID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Module`.
pub const ModuleID = struct {
    value: []const u8,
    pub fn toWire(self: ModuleID) []const u8 { return self.value; }
    pub fn deinit(self: *ModuleID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `ModuleConfigClient`.
pub const ModuleConfigClientID = struct {
    value: []const u8,
    pub fn toWire(self: ModuleConfigClientID) []const u8 { return self.value; }
    pub fn deinit(self: *ModuleConfigClientID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `ModuleSource`.
pub const ModuleSourceID = struct {
    value: []const u8,
    pub fn toWire(self: ModuleSourceID) []const u8 { return self.value; }
    pub fn deinit(self: *ModuleSourceID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Node`.
pub const NodeID = struct {
    value: []const u8,
    pub fn toWire(self: NodeID) []const u8 { return self.value; }
    pub fn deinit(self: *NodeID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `ObjectTypeDef`.
pub const ObjectTypeDefID = struct {
    value: []const u8,
    pub fn toWire(self: ObjectTypeDefID) []const u8 { return self.value; }
    pub fn deinit(self: *ObjectTypeDefID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Port`.
pub const PortID = struct {
    value: []const u8,
    pub fn toWire(self: PortID) []const u8 { return self.value; }
    pub fn deinit(self: *PortID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Query`.
pub const QueryID = struct {
    value: []const u8,
    pub fn toWire(self: QueryID) []const u8 { return self.value; }
    pub fn deinit(self: *QueryID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `RemoteGitMirror`.
pub const RemoteGitMirrorID = struct {
    value: []const u8,
    pub fn toWire(self: RemoteGitMirrorID) []const u8 { return self.value; }
    pub fn deinit(self: *RemoteGitMirrorID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `SDKConfig`.
pub const SDKConfigID = struct {
    value: []const u8,
    pub fn toWire(self: SDKConfigID) []const u8 { return self.value; }
    pub fn deinit(self: *SDKConfigID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `ScalarTypeDef`.
pub const ScalarTypeDefID = struct {
    value: []const u8,
    pub fn toWire(self: ScalarTypeDefID) []const u8 { return self.value; }
    pub fn deinit(self: *ScalarTypeDefID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `SearchResult`.
pub const SearchResultID = struct {
    value: []const u8,
    pub fn toWire(self: SearchResultID) []const u8 { return self.value; }
    pub fn deinit(self: *SearchResultID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `SearchSubmatch`.
pub const SearchSubmatchID = struct {
    value: []const u8,
    pub fn toWire(self: SearchSubmatchID) []const u8 { return self.value; }
    pub fn deinit(self: *SearchSubmatchID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Secret`.
pub const SecretID = struct {
    value: []const u8,
    pub fn toWire(self: SecretID) []const u8 { return self.value; }
    pub fn deinit(self: *SecretID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Service`.
pub const ServiceID = struct {
    value: []const u8,
    pub fn toWire(self: ServiceID) []const u8 { return self.value; }
    pub fn deinit(self: *ServiceID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Socket`.
pub const SocketID = struct {
    value: []const u8,
    pub fn toWire(self: SocketID) []const u8 { return self.value; }
    pub fn deinit(self: *SocketID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `SourceMap`.
pub const SourceMapID = struct {
    value: []const u8,
    pub fn toWire(self: SourceMapID) []const u8 { return self.value; }
    pub fn deinit(self: *SourceMapID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Stat`.
pub const StatID = struct {
    value: []const u8,
    pub fn toWire(self: StatID) []const u8 { return self.value; }
    pub fn deinit(self: *StatID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Syncer`.
pub const SyncerID = struct {
    value: []const u8,
    pub fn toWire(self: SyncerID) []const u8 { return self.value; }
    pub fn deinit(self: *SyncerID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Terminal`.
pub const TerminalID = struct {
    value: []const u8,
    pub fn toWire(self: TerminalID) []const u8 { return self.value; }
    pub fn deinit(self: *TerminalID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `TypeDef`.
pub const TypeDefID = struct {
    value: []const u8,
    pub fn toWire(self: TypeDefID) []const u8 { return self.value; }
    pub fn deinit(self: *TypeDefID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Up`.
pub const UpID = struct {
    value: []const u8,
    pub fn toWire(self: UpID) []const u8 { return self.value; }
    pub fn deinit(self: *UpID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `UpGroup`.
pub const UpGroupID = struct {
    value: []const u8,
    pub fn toWire(self: UpGroupID) []const u8 { return self.value; }
    pub fn deinit(self: *UpGroupID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Volume`.
pub const VolumeID = struct {
    value: []const u8,
    pub fn toWire(self: VolumeID) []const u8 { return self.value; }
    pub fn deinit(self: *VolumeID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Opaque engine ID for `Workspace`.
pub const WorkspaceID = struct {
    value: []const u8,
    pub fn toWire(self: WorkspaceID) []const u8 { return self.value; }
    pub fn deinit(self: *WorkspaceID, allocator: std.mem.Allocator) void {
        allocator.free(self.value);
    }
};

/// Key value object that represents a build argument.
pub const BuildArg = struct {
    /// The build argument name.
    name: []const u8,
    /// The build argument value.
    value: []const u8,
};

/// Key value object that represents a pipeline label.
pub const PipelineLabel = struct {
    /// Label name.
    name: []const u8,
    /// Label value.
    value: []const u8,
};

/// Port forwarding rules for tunneling network traffic.
pub const PortForward = struct {
    /// Destination port for traffic.
    backend: i64,
    /// Port to expose to clients. If unspecified, a default will be chosen.
    frontend: ?i64 = null,
    /// Transport layer protocol to use for traffic.
    protocol: ?NetworkProtocol = null,
};

/// Sharing mode of the cache volume.
pub const CacheSharingMode = enum {
    const Self = @This();
    /// Shares the cache volume amongst many build pipelines
    shared,
    /// Keeps a cache volume for a single build pipeline
    private,
    /// Shares the cache volume amongst many build pipelines, but will serialize the writes
    locked,

    /// GraphQL wire name for this enum value.
    pub fn toWire(self: Self) []const u8 {
        return switch (self) {
            .shared => "SHARED",
            .private => "PRIVATE",
            .locked => "LOCKED",
        };
    }

    /// Parse a wire name back into a tag.
    pub fn fromString(s: []const u8) !Self {
        if (std.mem.eql(u8, s, "SHARED")) return .shared;
        if (std.mem.eql(u8, s, "PRIVATE")) return .private;
        if (std.mem.eql(u8, s, "LOCKED")) return .locked;
        return error.UnknownEnumValue;
    }
};

/// Strategy to use when merging changesets with conflicting changes.
pub const ChangesetMergeConflict = enum {
    const Self = @This();
    /// Fail before attempting merge if file-level conflicts are detected
    failEarly,
    /// Attempt the merge and fail if git merge fails due to conflicts
    fail,
    /// Let git create conflict markers in files. For modify/delete conflicts, keeps the modified version. Fails on binary conflicts.
    leaveConflictMarkers,
    /// The conflict is resolved by applying the version of the calling changeset
    preferOurs,
    /// The conflict is resolved by applying the version of the other changeset
    preferTheirs,

    /// GraphQL wire name for this enum value.
    pub fn toWire(self: Self) []const u8 {
        return switch (self) {
            .failEarly => "FAIL_EARLY",
            .fail => "FAIL",
            .leaveConflictMarkers => "LEAVE_CONFLICT_MARKERS",
            .preferOurs => "PREFER_OURS",
            .preferTheirs => "PREFER_THEIRS",
        };
    }

    /// Parse a wire name back into a tag.
    pub fn fromString(s: []const u8) !Self {
        if (std.mem.eql(u8, s, "FAIL_EARLY")) return .failEarly;
        if (std.mem.eql(u8, s, "FAIL")) return .fail;
        if (std.mem.eql(u8, s, "LEAVE_CONFLICT_MARKERS")) return .leaveConflictMarkers;
        if (std.mem.eql(u8, s, "PREFER_OURS")) return .preferOurs;
        if (std.mem.eql(u8, s, "PREFER_THEIRS")) return .preferTheirs;
        return error.UnknownEnumValue;
    }
};

/// Strategy to use when merging multiple changesets with git octopus merge.
pub const ChangesetsMergeConflict = enum {
    const Self = @This();
    /// Fail before attempting merge if file-level conflicts are detected between any changesets
    failEarly,
    /// Attempt the octopus merge and fail if git merge fails due to conflicts
    fail,

    /// GraphQL wire name for this enum value.
    pub fn toWire(self: Self) []const u8 {
        return switch (self) {
            .failEarly => "FAIL_EARLY",
            .fail => "FAIL",
        };
    }

    /// Parse a wire name back into a tag.
    pub fn fromString(s: []const u8) !Self {
        if (std.mem.eql(u8, s, "FAIL_EARLY")) return .failEarly;
        if (std.mem.eql(u8, s, "FAIL")) return .fail;
        return error.UnknownEnumValue;
    }
};

/// The type of change for a diff stat entry.
pub const DiffStatKind = enum {
    const Self = @This();
    /// A file or directory was added.
    added,
    /// A file was modified.
    modified,
    /// A file or directory was removed.
    removed,
    /// A file was renamed.
    renamed,

    /// GraphQL wire name for this enum value.
    pub fn toWire(self: Self) []const u8 {
        return switch (self) {
            .added => "ADDED",
            .modified => "MODIFIED",
            .removed => "REMOVED",
            .renamed => "RENAMED",
        };
    }

    /// Parse a wire name back into a tag.
    pub fn fromString(s: []const u8) !Self {
        if (std.mem.eql(u8, s, "ADDED")) return .added;
        if (std.mem.eql(u8, s, "MODIFIED")) return .modified;
        if (std.mem.eql(u8, s, "REMOVED")) return .removed;
        if (std.mem.eql(u8, s, "RENAMED")) return .renamed;
        return error.UnknownEnumValue;
    }
};

/// File type.
pub const ExistsType = enum {
    const Self = @This();
    /// Tests path is a regular file
    regularType,
    /// Tests path is a directory
    directoryType,
    /// Tests path is a symlink
    symlinkType,

    /// GraphQL wire name for this enum value.
    pub fn toWire(self: Self) []const u8 {
        return switch (self) {
            .regularType => "REGULAR_TYPE",
            .directoryType => "DIRECTORY_TYPE",
            .symlinkType => "SYMLINK_TYPE",
        };
    }

    /// Parse a wire name back into a tag.
    pub fn fromString(s: []const u8) !Self {
        if (std.mem.eql(u8, s, "REGULAR_TYPE")) return .regularType;
        if (std.mem.eql(u8, s, "DIRECTORY_TYPE")) return .directoryType;
        if (std.mem.eql(u8, s, "SYMLINK_TYPE")) return .symlinkType;
        return error.UnknownEnumValue;
    }
};

/// File type.
pub const FileType = enum {
    const Self = @This();
    /// unknown file type
    unknown,
    /// regular file type
    regular,
    /// directory file type
    directory,
    /// symlink file type
    symlink,
    /// regular file type
    regularType,
    /// directory file type
    directoryType,
    /// symlink file type
    symlinkType,

    /// GraphQL wire name for this enum value.
    pub fn toWire(self: Self) []const u8 {
        return switch (self) {
            .unknown => "UNKNOWN",
            .regular => "REGULAR",
            .directory => "DIRECTORY",
            .symlink => "SYMLINK",
            .regularType => "REGULAR_TYPE",
            .directoryType => "DIRECTORY_TYPE",
            .symlinkType => "SYMLINK_TYPE",
        };
    }

    /// Parse a wire name back into a tag.
    pub fn fromString(s: []const u8) !Self {
        if (std.mem.eql(u8, s, "UNKNOWN")) return .unknown;
        if (std.mem.eql(u8, s, "REGULAR")) return .regular;
        if (std.mem.eql(u8, s, "DIRECTORY")) return .directory;
        if (std.mem.eql(u8, s, "SYMLINK")) return .symlink;
        if (std.mem.eql(u8, s, "REGULAR_TYPE")) return .regularType;
        if (std.mem.eql(u8, s, "DIRECTORY_TYPE")) return .directoryType;
        if (std.mem.eql(u8, s, "SYMLINK_TYPE")) return .symlinkType;
        return error.UnknownEnumValue;
    }
};

/// The behavior configured for function result caching.
pub const FunctionCachePolicy = enum {
    const Self = @This();
    default,
    perSession,
    never,

    /// GraphQL wire name for this enum value.
    pub fn toWire(self: Self) []const u8 {
        return switch (self) {
            .default => "Default",
            .perSession => "PerSession",
            .never => "Never",
        };
    }

    /// Parse a wire name back into a tag.
    pub fn fromString(s: []const u8) !Self {
        if (std.mem.eql(u8, s, "Default")) return .default;
        if (std.mem.eql(u8, s, "PerSession")) return .perSession;
        if (std.mem.eql(u8, s, "Never")) return .never;
        return error.UnknownEnumValue;
    }
};

/// Compression algorithm to use for image layers.
pub const ImageLayerCompression = enum {
    const Self = @This();
    gzip,
    zstd,
    eStarGZ,
    uncompressed,
    estargz,

    /// GraphQL wire name for this enum value.
    pub fn toWire(self: Self) []const u8 {
        return switch (self) {
            .gzip => "Gzip",
            .zstd => "Zstd",
            .eStarGZ => "EStarGZ",
            .uncompressed => "Uncompressed",
            .estargz => "ESTARGZ",
        };
    }

    /// Parse a wire name back into a tag.
    pub fn fromString(s: []const u8) !Self {
        if (std.mem.eql(u8, s, "Gzip")) return .gzip;
        if (std.mem.eql(u8, s, "Zstd")) return .zstd;
        if (std.mem.eql(u8, s, "EStarGZ")) return .eStarGZ;
        if (std.mem.eql(u8, s, "Uncompressed")) return .uncompressed;
        if (std.mem.eql(u8, s, "ESTARGZ")) return .estargz;
        return error.UnknownEnumValue;
    }
};

/// Mediatypes to use in published or exported image metadata.
pub const ImageMediaTypes = enum {
    const Self = @This();
    oCIMediaTypes,
    dockerMediaTypes,
    oci,
    docker,

    /// GraphQL wire name for this enum value.
    pub fn toWire(self: Self) []const u8 {
        return switch (self) {
            .oCIMediaTypes => "OCIMediaTypes",
            .dockerMediaTypes => "DockerMediaTypes",
            .oci => "OCI",
            .docker => "DOCKER",
        };
    }

    /// Parse a wire name back into a tag.
    pub fn fromString(s: []const u8) !Self {
        if (std.mem.eql(u8, s, "OCIMediaTypes")) return .oCIMediaTypes;
        if (std.mem.eql(u8, s, "DockerMediaTypes")) return .dockerMediaTypes;
        if (std.mem.eql(u8, s, "OCI")) return .oci;
        if (std.mem.eql(u8, s, "DOCKER")) return .docker;
        return error.UnknownEnumValue;
    }
};

/// Experimental features of a module
pub const ModuleSourceExperimentalFeature = enum {
    const Self = @This();
    /// Self calls
    selfCalls,

    /// GraphQL wire name for this enum value.
    pub fn toWire(self: Self) []const u8 {
        return switch (self) {
            .selfCalls => "SELF_CALLS",
        };
    }

    /// Parse a wire name back into a tag.
    pub fn fromString(s: []const u8) !Self {
        if (std.mem.eql(u8, s, "SELF_CALLS")) return .selfCalls;
        return error.UnknownEnumValue;
    }
};

/// The kind of module source.
pub const ModuleSourceKind = enum {
    const Self = @This();
    localSource,
    gitSource,
    dirSource,
    local,
    git,
    dir,

    /// GraphQL wire name for this enum value.
    pub fn toWire(self: Self) []const u8 {
        return switch (self) {
            .localSource => "LOCAL_SOURCE",
            .gitSource => "GIT_SOURCE",
            .dirSource => "DIR_SOURCE",
            .local => "LOCAL",
            .git => "GIT",
            .dir => "DIR",
        };
    }

    /// Parse a wire name back into a tag.
    pub fn fromString(s: []const u8) !Self {
        if (std.mem.eql(u8, s, "LOCAL_SOURCE")) return .localSource;
        if (std.mem.eql(u8, s, "GIT_SOURCE")) return .gitSource;
        if (std.mem.eql(u8, s, "DIR_SOURCE")) return .dirSource;
        if (std.mem.eql(u8, s, "LOCAL")) return .local;
        if (std.mem.eql(u8, s, "GIT")) return .git;
        if (std.mem.eql(u8, s, "DIR")) return .dir;
        return error.UnknownEnumValue;
    }
};

/// Transport layer network protocol associated to a port.
pub const NetworkProtocol = enum {
    const Self = @This();
    tcp,
    udp,

    /// GraphQL wire name for this enum value.
    pub fn toWire(self: Self) []const u8 {
        return switch (self) {
            .tcp => "TCP",
            .udp => "UDP",
        };
    }

    /// Parse a wire name back into a tag.
    pub fn fromString(s: []const u8) !Self {
        if (std.mem.eql(u8, s, "TCP")) return .tcp;
        if (std.mem.eql(u8, s, "UDP")) return .udp;
        return error.UnknownEnumValue;
    }
};

/// Expected return type of an execution
pub const ReturnType = enum {
    const Self = @This();
    /// A successful execution (exit code 0)
    success,
    /// A failed execution (exit codes 1-127 and 192-255)
    failure,
    /// Any execution (exit codes 0-127 and 192-255)
    any,

    /// GraphQL wire name for this enum value.
    pub fn toWire(self: Self) []const u8 {
        return switch (self) {
            .success => "SUCCESS",
            .failure => "FAILURE",
            .any => "ANY",
        };
    }

    /// Parse a wire name back into a tag.
    pub fn fromString(s: []const u8) !Self {
        if (std.mem.eql(u8, s, "SUCCESS")) return .success;
        if (std.mem.eql(u8, s, "FAILURE")) return .failure;
        if (std.mem.eql(u8, s, "ANY")) return .any;
        return error.UnknownEnumValue;
    }
};

/// Distinguishes the different kinds of TypeDefs.
pub const TypeDefKind = enum {
    const Self = @This();
    /// A string value.
    stringKind,
    /// An integer value.
    integerKind,
    /// A float value.
    floatKind,
    /// A boolean value.
    booleanKind,
    /// A scalar value of any basic kind.
    scalarKind,
    /// Always paired with a ListTypeDef.
    /// 
    /// A list of values all having the same type.
    listKind,
    /// Always paired with an ObjectTypeDef.
    /// 
    /// A named type defined in the GraphQL schema, with fields and functions.
    objectKind,
    /// Always paired with an InterfaceTypeDef.
    /// 
    /// A named type of functions that can be matched+implemented by other objects+interfaces.
    interfaceKind,
    /// A graphql input type, used only when representing the core API via TypeDefs.
    inputKind,
    /// A special kind used to signify that no value is returned.
    /// 
    /// This is used for functions that have no return value. The outer TypeDef specifying this Kind is always Optional, as the Void is never actually represented.
    voidKind,
    /// A GraphQL enum type and its values
    /// 
    /// Always paired with an EnumTypeDef.
    enumKind,
    /// A string value.
    string,
    /// An integer value.
    integer,
    /// A float value.
    float,
    /// A boolean value.
    boolean,
    /// A scalar value of any basic kind.
    scalar,
    /// Always paired with a ListTypeDef.
    /// 
    /// A list of values all having the same type.
    list,
    /// Always paired with an ObjectTypeDef.
    /// 
    /// A named type defined in the GraphQL schema, with fields and functions.
    object,
    /// Always paired with an InterfaceTypeDef.
    /// 
    /// A named type of functions that can be matched+implemented by other objects+interfaces.
    interface,
    /// A graphql input type, used only when representing the core API via TypeDefs.
    input,
    /// A special kind used to signify that no value is returned.
    /// 
    /// This is used for functions that have no return value. The outer TypeDef specifying this Kind is always Optional, as the Void is never actually represented.
    void,
    /// A GraphQL enum type and its values
    /// 
    /// Always paired with an EnumTypeDef.
    @"enum",

    /// GraphQL wire name for this enum value.
    pub fn toWire(self: Self) []const u8 {
        return switch (self) {
            .stringKind => "STRING_KIND",
            .integerKind => "INTEGER_KIND",
            .floatKind => "FLOAT_KIND",
            .booleanKind => "BOOLEAN_KIND",
            .scalarKind => "SCALAR_KIND",
            .listKind => "LIST_KIND",
            .objectKind => "OBJECT_KIND",
            .interfaceKind => "INTERFACE_KIND",
            .inputKind => "INPUT_KIND",
            .voidKind => "VOID_KIND",
            .enumKind => "ENUM_KIND",
            .string => "STRING",
            .integer => "INTEGER",
            .float => "FLOAT",
            .boolean => "BOOLEAN",
            .scalar => "SCALAR",
            .list => "LIST",
            .object => "OBJECT",
            .interface => "INTERFACE",
            .input => "INPUT",
            .void => "VOID",
            .@"enum" => "ENUM",
        };
    }

    /// Parse a wire name back into a tag.
    pub fn fromString(s: []const u8) !Self {
        if (std.mem.eql(u8, s, "STRING_KIND")) return .stringKind;
        if (std.mem.eql(u8, s, "INTEGER_KIND")) return .integerKind;
        if (std.mem.eql(u8, s, "FLOAT_KIND")) return .floatKind;
        if (std.mem.eql(u8, s, "BOOLEAN_KIND")) return .booleanKind;
        if (std.mem.eql(u8, s, "SCALAR_KIND")) return .scalarKind;
        if (std.mem.eql(u8, s, "LIST_KIND")) return .listKind;
        if (std.mem.eql(u8, s, "OBJECT_KIND")) return .objectKind;
        if (std.mem.eql(u8, s, "INTERFACE_KIND")) return .interfaceKind;
        if (std.mem.eql(u8, s, "INPUT_KIND")) return .inputKind;
        if (std.mem.eql(u8, s, "VOID_KIND")) return .voidKind;
        if (std.mem.eql(u8, s, "ENUM_KIND")) return .enumKind;
        if (std.mem.eql(u8, s, "STRING")) return .string;
        if (std.mem.eql(u8, s, "INTEGER")) return .integer;
        if (std.mem.eql(u8, s, "FLOAT")) return .float;
        if (std.mem.eql(u8, s, "BOOLEAN")) return .boolean;
        if (std.mem.eql(u8, s, "SCALAR")) return .scalar;
        if (std.mem.eql(u8, s, "LIST")) return .list;
        if (std.mem.eql(u8, s, "OBJECT")) return .object;
        if (std.mem.eql(u8, s, "INTERFACE")) return .interface;
        if (std.mem.eql(u8, s, "INPUT")) return .input;
        if (std.mem.eql(u8, s, "VOID")) return .void;
        if (std.mem.eql(u8, s, "ENUM")) return .@"enum";
        return error.UnknownEnumValue;
    }
};

/// The root of the DAG.
pub const Query = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// initialize an address to load directories, containers, secrets or other object types.
    pub fn address(self: Query, value: []const u8) !Address {
        var s = try self.selection.select(self.arena, "address");
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, value) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Constructs a cache volume for a given cache key.
    pub fn cacheVolume(self: Query, key: []const u8, options: struct {
        /// Identifier of the directory to use as the cache volume's root.
        source: ?Directory = null,
        /// Sharing mode of the cache volume.
        sharing: ?CacheSharingMode = null,
        /// A user:group to set for the cache volume root.
        /// 
        /// The user and group can either be an ID (1000:1000) or a name (foo:bar).
        /// 
        /// If the group is omitted, it defaults to the same as the user.
        owner: ?[]const u8 = null,
    }) !CacheVolume {
        var s = try self.selection.select(self.arena, "cacheVolume");
        s = try s.arg(self.arena, "key", .{ .eager = try qb.serializeValue(self.arena, key) });
        if (options.source) |__v| {
            var __id = try __v.id();
            defer __id.deinit(self.allocator);
            s = try s.arg(self.arena, "source", .{ .eager = try qb.serializeValue(self.arena, __id) });
        }
        if (options.sharing) |__v| s = try s.arg(self.arena, "sharing", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.owner) |__v| s = try s.arg(self.arena, "owner", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Creates an empty changeset
    pub fn changeset(self: Query) !Changeset {
        const s = try self.selection.select(self.arena, "changeset");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Dagger Cloud configuration and state
    pub fn cloud(self: Query) !Cloud {
        const s = try self.selection.select(self.arena, "cloud");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Creates a scratch container, with no image or metadata.
    /// 
    /// To pull an image, follow up with the "from" function.
    pub fn container(self: Query, options: struct {
        /// Platform to initialize the container with. Defaults to the native platform of the current engine
        platform: ?Platform = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "container");
        if (options.platform) |__v| s = try s.arg(self.arena, "platform", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Returns the current environment
    /// 
    /// When called from a function invoked via an LLM tool call, this will be the LLM's current environment, including any modifications made through calling tools. Env values returned by functions become the new environment for subsequent calls, and Changeset values returned by functions are applied to the environment's workspace.
    /// 
    /// When called from a module function outside of an LLM, this returns an Env with the current module installed, and with the current module's source directory as its workspace.
    pub fn currentEnv(self: Query) !Env {
        const s = try self.selection.select(self.arena, "currentEnv");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The FunctionCall context that the SDK caller is currently executing in.
    /// 
    /// If the caller is not currently executing in a function, this will return an error.
    pub fn currentFunctionCall(self: Query) !FunctionCall {
        const s = try self.selection.select(self.arena, "currentFunctionCall");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The module currently being served in the session, if any.
    pub fn currentModule(self: Query) !CurrentModule {
        const s = try self.selection.select(self.arena, "currentModule");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The TypeDef representations of the objects currently being served in the session.
    pub fn currentTypeDefs(self: Query, options: struct {
        /// Return the full referenced typedef closure instead of only top-level served typedefs.
        returnAllTypes: ?bool = null,
        /// Strip core API functions from the Query type, leaving only module-sourced functions (constructors, entrypoint proxies, etc.).
        /// 
        /// Core types (Container, Directory, etc.) are kept so return types and method chaining still work.
        hideCore: ?bool = null,
    }) ![]const TypeDef {
        var s = try self.selection.select(self.arena, "currentTypeDefs");
        if (options.returnAllTypes) |__v| s = try s.arg(self.arena, "returnAllTypes", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.hideCore) |__v| s = try s.arg(self.arena, "hideCore", .{ .eager = try qb.serializeValue(self.arena, __v) });
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(TypeDef, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(TypeDef, self, "TypeDef", __id);
        return __out;
    }

    /// Detect and return the current workspace.
    pub fn currentWorkspace(self: Query) !Workspace {
        const s = try self.selection.select(self.arena, "currentWorkspace");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The default platform of the engine.
    pub fn defaultPlatform(self: Query) !Platform {
        const s = try self.selection.select(self.arena, "defaultPlatform");
        const __s = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = __s };
    }

    /// Creates an empty directory.
    pub fn directory(self: Query) !Directory {
        const s = try self.selection.select(self.arena, "directory");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The Dagger engine container configuration and state
    pub fn engine(self: Query) !Engine {
        const s = try self.selection.select(self.arena, "engine");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Initializes a new environment
    pub fn env(self: Query, options: struct {
        /// Give the environment the same privileges as the caller: core API including host access, current module, and dependencies
        privileged: ?bool = null,
        /// Allow new outputs to be declared and saved in the environment
        writable: ?bool = null,
    }) !Env {
        var s = try self.selection.select(self.arena, "env");
        if (options.privileged) |__v| s = try s.arg(self.arena, "privileged", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.writable) |__v| s = try s.arg(self.arena, "writable", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Initialize an environment file
    pub fn envFile(self: Query, options: struct {
        /// Replace "${VAR}" or "$VAR" with the value of other vars
        expand: ?bool = null,
    }) !EnvFile {
        var s = try self.selection.select(self.arena, "envFile");
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create a new error.
    pub fn @"error"(self: Query, message: []const u8) !Error {
        var s = try self.selection.select(self.arena, "error");
        s = try s.arg(self.arena, "message", .{ .eager = try qb.serializeValue(self.arena, message) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Creates a file with the specified contents.
    pub fn file(self: Query, name: []const u8, contents: []const u8, options: struct {
        /// Permissions of the new file. Example: 0600
        permissions: ?i64 = null,
    }) !File {
        var s = try self.selection.select(self.arena, "file");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "contents", .{ .eager = try qb.serializeValue(self.arena, contents) });
        if (options.permissions) |__v| s = try s.arg(self.arena, "permissions", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Creates a function.
    pub fn function(self: Query, name: []const u8, returnType: TypeDef) !Function {
        var s = try self.selection.select(self.arena, "function");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_returnType = try returnType.id();
        defer __id_returnType.deinit(self.allocator);
        s = try s.arg(self.arena, "returnType", .{ .eager = try qb.serializeValue(self.arena, __id_returnType) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create a code generation result, given a directory containing the generated code.
    pub fn generatedCode(self: Query, code: Directory) !GeneratedCode {
        var s = try self.selection.select(self.arena, "generatedCode");
        var __id_code = try code.id();
        defer __id_code.deinit(self.allocator);
        s = try s.arg(self.arena, "code", .{ .eager = try qb.serializeValue(self.arena, __id_code) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Queries a Git repository.
    pub fn git(self: Query, url: []const u8, options: struct {
        /// DEPRECATED: Set to true to keep .git directory.
        keepGitDir: ?bool = null,
        /// Set SSH known hosts
        sshKnownHosts: ?[]const u8 = null,
        /// Set SSH auth socket
        sshAuthSocket: ?Socket = null,
        /// Username used to populate the password during basic HTTP Authorization
        httpAuthUsername: ?[]const u8 = null,
        /// Secret used to populate the password during basic HTTP Authorization
        httpAuthToken: ?Secret = null,
        /// Secret used to populate the Authorization HTTP header
        httpAuthHeader: ?Secret = null,
        /// A service which must be started before the repo is fetched.
        experimentalServiceHost: ?Service = null,
    }) !GitRepository {
        var s = try self.selection.select(self.arena, "git");
        s = try s.arg(self.arena, "url", .{ .eager = try qb.serializeValue(self.arena, url) });
        if (options.keepGitDir) |__v| s = try s.arg(self.arena, "keepGitDir", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.sshKnownHosts) |__v| s = try s.arg(self.arena, "sshKnownHosts", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.sshAuthSocket) |__v| {
            var __id = try __v.id();
            defer __id.deinit(self.allocator);
            s = try s.arg(self.arena, "sshAuthSocket", .{ .eager = try qb.serializeValue(self.arena, __id) });
        }
        if (options.httpAuthUsername) |__v| s = try s.arg(self.arena, "httpAuthUsername", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.httpAuthToken) |__v| {
            var __id = try __v.id();
            defer __id.deinit(self.allocator);
            s = try s.arg(self.arena, "httpAuthToken", .{ .eager = try qb.serializeValue(self.arena, __id) });
        }
        if (options.httpAuthHeader) |__v| {
            var __id = try __v.id();
            defer __id.deinit(self.allocator);
            s = try s.arg(self.arena, "httpAuthHeader", .{ .eager = try qb.serializeValue(self.arena, __id) });
        }
        if (options.experimentalServiceHost) |__v| {
            var __id = try __v.id();
            defer __id.deinit(self.allocator);
            s = try s.arg(self.arena, "experimentalServiceHost", .{ .eager = try qb.serializeValue(self.arena, __id) });
        }
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Queries the host environment.
    pub fn host(self: Query) !Host {
        const s = try self.selection.select(self.arena, "host");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Returns a file containing an http remote url content.
    pub fn http(self: Query, url: []const u8, options: struct {
        /// File name to use for the file. Defaults to the last part of the URL.
        name: ?[]const u8 = null,
        /// Permissions to set on the file.
        permissions: ?i64 = null,
        /// Expected digest of the downloaded content (e.g., "sha256:...").
        checksum: ?[]const u8 = null,
        /// Secret used to populate the Authorization HTTP header
        authHeader: ?Secret = null,
        /// A service which must be started before the URL is fetched.
        experimentalServiceHost: ?Service = null,
    }) !File {
        var s = try self.selection.select(self.arena, "http");
        s = try s.arg(self.arena, "url", .{ .eager = try qb.serializeValue(self.arena, url) });
        if (options.name) |__v| s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.permissions) |__v| s = try s.arg(self.arena, "permissions", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.checksum) |__v| s = try s.arg(self.arena, "checksum", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.authHeader) |__v| {
            var __id = try __v.id();
            defer __id.deinit(self.allocator);
            s = try s.arg(self.arena, "authHeader", .{ .eager = try qb.serializeValue(self.arena, __id) });
        }
        if (options.experimentalServiceHost) |__v| {
            var __id = try __v.id();
            defer __id.deinit(self.allocator);
            s = try s.arg(self.arena, "experimentalServiceHost", .{ .eager = try qb.serializeValue(self.arena, __id) });
        }
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// A unique identifier for this Query.
    pub fn id(self: Query) !QueryID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// Initialize a JSON value
    pub fn json(self: Query) !JSONValue {
        const s = try self.selection.select(self.arena, "json");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Initialize a Large Language Model (LLM)
    pub fn llm(self: Query, options: struct {
        /// Model to use
        model: ?[]const u8 = null,
        /// Cap the number of API calls for this LLM
        maxAPICalls: ?i64 = null,
    }) !LLM {
        var s = try self.selection.select(self.arena, "llm");
        if (options.model) |__v| s = try s.arg(self.arena, "model", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.maxAPICalls) |__v| s = try s.arg(self.arena, "maxAPICalls", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create a new module.
    pub fn module(self: Query) !Module {
        const s = try self.selection.select(self.arena, "module");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create a new module source instance from a source ref string
    pub fn moduleSource(self: Query, refString: []const u8, options: struct {
        /// The pinned version of the module source
        refPin: ?[]const u8 = null,
        /// If true, do not attempt to find dagger.json in a parent directory of the provided path. Only relevant for local module sources.
        disableFindUp: ?bool = null,
        /// If true, do not error out if the provided ref string is a local path and does not exist yet. Useful when initializing new modules in directories that don't exist yet.
        allowNotExists: ?bool = null,
        /// If set, error out if the ref string is not of the provided requireKind.
        requireKind: ?ModuleSourceKind = null,
    }) !ModuleSource {
        var s = try self.selection.select(self.arena, "moduleSource");
        s = try s.arg(self.arena, "refString", .{ .eager = try qb.serializeValue(self.arena, refString) });
        if (options.refPin) |__v| s = try s.arg(self.arena, "refPin", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.disableFindUp) |__v| s = try s.arg(self.arena, "disableFindUp", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.allowNotExists) |__v| s = try s.arg(self.arena, "allowNotExists", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.requireKind) |__v| s = try s.arg(self.arena, "requireKind", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Load any object by its ID.
    pub fn node(self: Query, id_arg: []const u8) !?Node {
        var s = try self.selection.select(self.arena, "node");
        s = try s.arg(self.arena, "id", .{ .eager = try qb.serializeValue(self.arena, id_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Creates a new secret.
    pub fn secret(self: Query, uri: []const u8, options: struct {
        /// If set, the given string will be used as the cache key for this secret. This means that any secrets with the same cache key will be considered equivalent in terms of cache lookups, even if they have different URIs or plaintext values.
        /// 
        /// For example, two secrets with the same cache key provided as secret env vars to other wise equivalent containers will result in the container withExecs hitting the cache for each other.
        /// 
        /// If not set, the cache key for the secret will be derived from its plaintext value as looked up when the secret is constructed.
        cacheKey: ?[]const u8 = null,
    }) !Secret {
        var s = try self.selection.select(self.arena, "secret");
        s = try s.arg(self.arena, "uri", .{ .eager = try qb.serializeValue(self.arena, uri) });
        if (options.cacheKey) |__v| s = try s.arg(self.arena, "cacheKey", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Sets a secret given a user defined name to its plaintext and returns the secret.
    /// 
    /// The plaintext value is limited to a size of 128000 bytes.
    pub fn setSecret(self: Query, name: []const u8, plaintext: []const u8) !Secret {
        var s = try self.selection.select(self.arena, "setSecret");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "plaintext", .{ .eager = try qb.serializeValue(self.arena, plaintext) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Creates source map metadata.
    pub fn sourceMap(self: Query, filename: []const u8, line: i64, column: i64) !SourceMap {
        var s = try self.selection.select(self.arena, "sourceMap");
        s = try s.arg(self.arena, "filename", .{ .eager = try qb.serializeValue(self.arena, filename) });
        s = try s.arg(self.arena, "line", .{ .eager = try qb.serializeValue(self.arena, line) });
        s = try s.arg(self.arena, "column", .{ .eager = try qb.serializeValue(self.arena, column) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Constructs an SSHFS volume.
    pub fn sshfsVolume(self: Query, endpoint: []const u8, privateKey: Secret, options: struct {
        /// known_hosts material used to verify the remote host key. Required unless insecureSkipHostKeyCheck is true.
        knownHosts: ?Secret = null,
        /// Optional cache equivalence key. If set, volumes with the same cacheKey may be considered equivalent for cache lookups, still subject to their resource dependencies.
        cacheKey: ?[]const u8 = null,
        /// Disable SSH host key verification. This is insecure and must be explicitly opted into.
        insecureSkipHostKeyCheck: ?bool = null,
        /// Service to use as the SSHFS network endpoint while verifying the original host key.
        experimentalServiceHost: ?Service = null,
    }) !Volume {
        var s = try self.selection.select(self.arena, "sshfsVolume");
        s = try s.arg(self.arena, "endpoint", .{ .eager = try qb.serializeValue(self.arena, endpoint) });
        var __id_privateKey = try privateKey.id();
        defer __id_privateKey.deinit(self.allocator);
        s = try s.arg(self.arena, "privateKey", .{ .eager = try qb.serializeValue(self.arena, __id_privateKey) });
        if (options.knownHosts) |__v| {
            var __id = try __v.id();
            defer __id.deinit(self.allocator);
            s = try s.arg(self.arena, "knownHosts", .{ .eager = try qb.serializeValue(self.arena, __id) });
        }
        if (options.cacheKey) |__v| s = try s.arg(self.arena, "cacheKey", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.insecureSkipHostKeyCheck) |__v| s = try s.arg(self.arena, "insecureSkipHostKeyCheck", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.experimentalServiceHost) |__v| {
            var __id = try __v.id();
            defer __id.deinit(self.allocator);
            s = try s.arg(self.arena, "experimentalServiceHost", .{ .eager = try qb.serializeValue(self.arena, __id) });
        }
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create a new TypeDef.
    pub fn typeDef(self: Query) !TypeDef {
        const s = try self.selection.select(self.arena, "typeDef");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Get the current Dagger Engine version.
    pub fn version(self: Query) ![]u8 {
        const s = try self.selection.select(self.arena, "version");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    // ── node loaders ───────────────────────────────────────────

    /// Load a Address from its ID.
    pub fn loadAddressFromID(self: Query, id_arg: AddressID) !Address {
        return loadNode(Address, self, "Address", id_arg.value);
    }

    /// Load a Binding from its ID.
    pub fn loadBindingFromID(self: Query, id_arg: BindingID) !Binding {
        return loadNode(Binding, self, "Binding", id_arg.value);
    }

    /// Load a CacheVolume from its ID.
    pub fn loadCacheVolumeFromID(self: Query, id_arg: CacheVolumeID) !CacheVolume {
        return loadNode(CacheVolume, self, "CacheVolume", id_arg.value);
    }

    /// Load a Changeset from its ID.
    pub fn loadChangesetFromID(self: Query, id_arg: ChangesetID) !Changeset {
        return loadNode(Changeset, self, "Changeset", id_arg.value);
    }

    /// Load a Check from its ID.
    pub fn loadCheckFromID(self: Query, id_arg: CheckID) !Check {
        return loadNode(Check, self, "Check", id_arg.value);
    }

    /// Load a CheckGroup from its ID.
    pub fn loadCheckGroupFromID(self: Query, id_arg: CheckGroupID) !CheckGroup {
        return loadNode(CheckGroup, self, "CheckGroup", id_arg.value);
    }

    /// Load a ClientFilesyncMirror from its ID.
    pub fn loadClientFilesyncMirrorFromID(self: Query, id_arg: ClientFilesyncMirrorID) !ClientFilesyncMirror {
        return loadNode(ClientFilesyncMirror, self, "ClientFilesyncMirror", id_arg.value);
    }

    /// Load a Cloud from its ID.
    pub fn loadCloudFromID(self: Query, id_arg: CloudID) !Cloud {
        return loadNode(Cloud, self, "Cloud", id_arg.value);
    }

    /// Load a Container from its ID.
    pub fn loadContainerFromID(self: Query, id_arg: ContainerID) !Container {
        return loadNode(Container, self, "Container", id_arg.value);
    }

    /// Load a CurrentModule from its ID.
    pub fn loadCurrentModuleFromID(self: Query, id_arg: CurrentModuleID) !CurrentModule {
        return loadNode(CurrentModule, self, "CurrentModule", id_arg.value);
    }

    /// Load a DiffStat from its ID.
    pub fn loadDiffStatFromID(self: Query, id_arg: DiffStatID) !DiffStat {
        return loadNode(DiffStat, self, "DiffStat", id_arg.value);
    }

    /// Load a Directory from its ID.
    pub fn loadDirectoryFromID(self: Query, id_arg: DirectoryID) !Directory {
        return loadNode(Directory, self, "Directory", id_arg.value);
    }

    /// Load a Engine from its ID.
    pub fn loadEngineFromID(self: Query, id_arg: EngineID) !Engine {
        return loadNode(Engine, self, "Engine", id_arg.value);
    }

    /// Load a EngineCache from its ID.
    pub fn loadEngineCacheFromID(self: Query, id_arg: EngineCacheID) !EngineCache {
        return loadNode(EngineCache, self, "EngineCache", id_arg.value);
    }

    /// Load a EngineCacheEntry from its ID.
    pub fn loadEngineCacheEntryFromID(self: Query, id_arg: EngineCacheEntryID) !EngineCacheEntry {
        return loadNode(EngineCacheEntry, self, "EngineCacheEntry", id_arg.value);
    }

    /// Load a EngineCacheEntrySet from its ID.
    pub fn loadEngineCacheEntrySetFromID(self: Query, id_arg: EngineCacheEntrySetID) !EngineCacheEntrySet {
        return loadNode(EngineCacheEntrySet, self, "EngineCacheEntrySet", id_arg.value);
    }

    /// Load a EnumTypeDef from its ID.
    pub fn loadEnumTypeDefFromID(self: Query, id_arg: EnumTypeDefID) !EnumTypeDef {
        return loadNode(EnumTypeDef, self, "EnumTypeDef", id_arg.value);
    }

    /// Load a EnumValueTypeDef from its ID.
    pub fn loadEnumValueTypeDefFromID(self: Query, id_arg: EnumValueTypeDefID) !EnumValueTypeDef {
        return loadNode(EnumValueTypeDef, self, "EnumValueTypeDef", id_arg.value);
    }

    /// Load a Env from its ID.
    pub fn loadEnvFromID(self: Query, id_arg: EnvID) !Env {
        return loadNode(Env, self, "Env", id_arg.value);
    }

    /// Load a EnvFile from its ID.
    pub fn loadEnvFileFromID(self: Query, id_arg: EnvFileID) !EnvFile {
        return loadNode(EnvFile, self, "EnvFile", id_arg.value);
    }

    /// Load a EnvVariable from its ID.
    pub fn loadEnvVariableFromID(self: Query, id_arg: EnvVariableID) !EnvVariable {
        return loadNode(EnvVariable, self, "EnvVariable", id_arg.value);
    }

    /// Load a Error from its ID.
    pub fn loadErrorFromID(self: Query, id_arg: ErrorID) !Error {
        return loadNode(Error, self, "Error", id_arg.value);
    }

    /// Load a ErrorValue from its ID.
    pub fn loadErrorValueFromID(self: Query, id_arg: ErrorValueID) !ErrorValue {
        return loadNode(ErrorValue, self, "ErrorValue", id_arg.value);
    }

    /// Load a Exportable from its ID.
    pub fn loadExportableFromID(self: Query, id_arg: ExportableID) !Exportable {
        return loadNode(Exportable, self, "Exportable", id_arg.value);
    }

    /// Load a FieldTypeDef from its ID.
    pub fn loadFieldTypeDefFromID(self: Query, id_arg: FieldTypeDefID) !FieldTypeDef {
        return loadNode(FieldTypeDef, self, "FieldTypeDef", id_arg.value);
    }

    /// Load a File from its ID.
    pub fn loadFileFromID(self: Query, id_arg: FileID) !File {
        return loadNode(File, self, "File", id_arg.value);
    }

    /// Load a Function from its ID.
    pub fn loadFunctionFromID(self: Query, id_arg: FunctionID) !Function {
        return loadNode(Function, self, "Function", id_arg.value);
    }

    /// Load a FunctionArg from its ID.
    pub fn loadFunctionArgFromID(self: Query, id_arg: FunctionArgID) !FunctionArg {
        return loadNode(FunctionArg, self, "FunctionArg", id_arg.value);
    }

    /// Load a FunctionCall from its ID.
    pub fn loadFunctionCallFromID(self: Query, id_arg: FunctionCallID) !FunctionCall {
        return loadNode(FunctionCall, self, "FunctionCall", id_arg.value);
    }

    /// Load a FunctionCallArgValue from its ID.
    pub fn loadFunctionCallArgValueFromID(self: Query, id_arg: FunctionCallArgValueID) !FunctionCallArgValue {
        return loadNode(FunctionCallArgValue, self, "FunctionCallArgValue", id_arg.value);
    }

    /// Load a GeneratedCode from its ID.
    pub fn loadGeneratedCodeFromID(self: Query, id_arg: GeneratedCodeID) !GeneratedCode {
        return loadNode(GeneratedCode, self, "GeneratedCode", id_arg.value);
    }

    /// Load a Generator from its ID.
    pub fn loadGeneratorFromID(self: Query, id_arg: GeneratorID) !Generator {
        return loadNode(Generator, self, "Generator", id_arg.value);
    }

    /// Load a GeneratorGroup from its ID.
    pub fn loadGeneratorGroupFromID(self: Query, id_arg: GeneratorGroupID) !GeneratorGroup {
        return loadNode(GeneratorGroup, self, "GeneratorGroup", id_arg.value);
    }

    /// Load a GitRef from its ID.
    pub fn loadGitRefFromID(self: Query, id_arg: GitRefID) !GitRef {
        return loadNode(GitRef, self, "GitRef", id_arg.value);
    }

    /// Load a GitRepository from its ID.
    pub fn loadGitRepositoryFromID(self: Query, id_arg: GitRepositoryID) !GitRepository {
        return loadNode(GitRepository, self, "GitRepository", id_arg.value);
    }

    /// Load a HTTPState from its ID.
    pub fn loadHTTPStateFromID(self: Query, id_arg: HTTPStateID) !HTTPState {
        return loadNode(HTTPState, self, "HTTPState", id_arg.value);
    }

    /// Load a HealthcheckConfig from its ID.
    pub fn loadHealthcheckConfigFromID(self: Query, id_arg: HealthcheckConfigID) !HealthcheckConfig {
        return loadNode(HealthcheckConfig, self, "HealthcheckConfig", id_arg.value);
    }

    /// Load a Host from its ID.
    pub fn loadHostFromID(self: Query, id_arg: HostID) !Host {
        return loadNode(Host, self, "Host", id_arg.value);
    }

    /// Load a InputTypeDef from its ID.
    pub fn loadInputTypeDefFromID(self: Query, id_arg: InputTypeDefID) !InputTypeDef {
        return loadNode(InputTypeDef, self, "InputTypeDef", id_arg.value);
    }

    /// Load a InterfaceTypeDef from its ID.
    pub fn loadInterfaceTypeDefFromID(self: Query, id_arg: InterfaceTypeDefID) !InterfaceTypeDef {
        return loadNode(InterfaceTypeDef, self, "InterfaceTypeDef", id_arg.value);
    }

    /// Load a JSONValue from its ID.
    pub fn loadJSONValueFromID(self: Query, id_arg: JSONValueID) !JSONValue {
        return loadNode(JSONValue, self, "JSONValue", id_arg.value);
    }

    /// Load a LLM from its ID.
    pub fn loadLLMFromID(self: Query, id_arg: LLMID) !LLM {
        return loadNode(LLM, self, "LLM", id_arg.value);
    }

    /// Load a LLMTokenUsage from its ID.
    pub fn loadLLMTokenUsageFromID(self: Query, id_arg: LLMTokenUsageID) !LLMTokenUsage {
        return loadNode(LLMTokenUsage, self, "LLMTokenUsage", id_arg.value);
    }

    /// Load a Label from its ID.
    pub fn loadLabelFromID(self: Query, id_arg: LabelID) !Label {
        return loadNode(Label, self, "Label", id_arg.value);
    }

    /// Load a ListTypeDef from its ID.
    pub fn loadListTypeDefFromID(self: Query, id_arg: ListTypeDefID) !ListTypeDef {
        return loadNode(ListTypeDef, self, "ListTypeDef", id_arg.value);
    }

    /// Load a Module from its ID.
    pub fn loadModuleFromID(self: Query, id_arg: ModuleID) !Module {
        return loadNode(Module, self, "Module", id_arg.value);
    }

    /// Load a ModuleConfigClient from its ID.
    pub fn loadModuleConfigClientFromID(self: Query, id_arg: ModuleConfigClientID) !ModuleConfigClient {
        return loadNode(ModuleConfigClient, self, "ModuleConfigClient", id_arg.value);
    }

    /// Load a ModuleSource from its ID.
    pub fn loadModuleSourceFromID(self: Query, id_arg: ModuleSourceID) !ModuleSource {
        return loadNode(ModuleSource, self, "ModuleSource", id_arg.value);
    }

    /// Load a Node from its ID.
    pub fn loadNodeFromID(self: Query, id_arg: NodeID) !Node {
        return loadNode(Node, self, "Node", id_arg.value);
    }

    /// Load a ObjectTypeDef from its ID.
    pub fn loadObjectTypeDefFromID(self: Query, id_arg: ObjectTypeDefID) !ObjectTypeDef {
        return loadNode(ObjectTypeDef, self, "ObjectTypeDef", id_arg.value);
    }

    /// Load a Port from its ID.
    pub fn loadPortFromID(self: Query, id_arg: PortID) !Port {
        return loadNode(Port, self, "Port", id_arg.value);
    }

    /// Load a Query from its ID.
    pub fn loadQueryFromID(self: Query, id_arg: QueryID) !Query {
        return loadNode(Query, self, "Query", id_arg.value);
    }

    /// Load a RemoteGitMirror from its ID.
    pub fn loadRemoteGitMirrorFromID(self: Query, id_arg: RemoteGitMirrorID) !RemoteGitMirror {
        return loadNode(RemoteGitMirror, self, "RemoteGitMirror", id_arg.value);
    }

    /// Load a SDKConfig from its ID.
    pub fn loadSDKConfigFromID(self: Query, id_arg: SDKConfigID) !SDKConfig {
        return loadNode(SDKConfig, self, "SDKConfig", id_arg.value);
    }

    /// Load a ScalarTypeDef from its ID.
    pub fn loadScalarTypeDefFromID(self: Query, id_arg: ScalarTypeDefID) !ScalarTypeDef {
        return loadNode(ScalarTypeDef, self, "ScalarTypeDef", id_arg.value);
    }

    /// Load a SearchResult from its ID.
    pub fn loadSearchResultFromID(self: Query, id_arg: SearchResultID) !SearchResult {
        return loadNode(SearchResult, self, "SearchResult", id_arg.value);
    }

    /// Load a SearchSubmatch from its ID.
    pub fn loadSearchSubmatchFromID(self: Query, id_arg: SearchSubmatchID) !SearchSubmatch {
        return loadNode(SearchSubmatch, self, "SearchSubmatch", id_arg.value);
    }

    /// Load a Secret from its ID.
    pub fn loadSecretFromID(self: Query, id_arg: SecretID) !Secret {
        return loadNode(Secret, self, "Secret", id_arg.value);
    }

    /// Load a Service from its ID.
    pub fn loadServiceFromID(self: Query, id_arg: ServiceID) !Service {
        return loadNode(Service, self, "Service", id_arg.value);
    }

    /// Load a Socket from its ID.
    pub fn loadSocketFromID(self: Query, id_arg: SocketID) !Socket {
        return loadNode(Socket, self, "Socket", id_arg.value);
    }

    /// Load a SourceMap from its ID.
    pub fn loadSourceMapFromID(self: Query, id_arg: SourceMapID) !SourceMap {
        return loadNode(SourceMap, self, "SourceMap", id_arg.value);
    }

    /// Load a Stat from its ID.
    pub fn loadStatFromID(self: Query, id_arg: StatID) !Stat {
        return loadNode(Stat, self, "Stat", id_arg.value);
    }

    /// Load a Syncer from its ID.
    pub fn loadSyncerFromID(self: Query, id_arg: SyncerID) !Syncer {
        return loadNode(Syncer, self, "Syncer", id_arg.value);
    }

    /// Load a Terminal from its ID.
    pub fn loadTerminalFromID(self: Query, id_arg: TerminalID) !Terminal {
        return loadNode(Terminal, self, "Terminal", id_arg.value);
    }

    /// Load a TypeDef from its ID.
    pub fn loadTypeDefFromID(self: Query, id_arg: TypeDefID) !TypeDef {
        return loadNode(TypeDef, self, "TypeDef", id_arg.value);
    }

    /// Load a Up from its ID.
    pub fn loadUpFromID(self: Query, id_arg: UpID) !Up {
        return loadNode(Up, self, "Up", id_arg.value);
    }

    /// Load a UpGroup from its ID.
    pub fn loadUpGroupFromID(self: Query, id_arg: UpGroupID) !UpGroup {
        return loadNode(UpGroup, self, "UpGroup", id_arg.value);
    }

    /// Load a Volume from its ID.
    pub fn loadVolumeFromID(self: Query, id_arg: VolumeID) !Volume {
        return loadNode(Volume, self, "Volume", id_arg.value);
    }

    /// Load a Workspace from its ID.
    pub fn loadWorkspaceFromID(self: Query, id_arg: WorkspaceID) !Workspace {
        return loadNode(Workspace, self, "Workspace", id_arg.value);
    }

};

/// A standardized address to load containers, directories, secrets, and other object types. Address format depends on the type, and is validated at type selection.
pub const Address = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// Load a container from the address.
    pub fn container(self: Address) !Container {
        const s = try self.selection.select(self.arena, "container");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Load a directory from the address.
    pub fn directory(self: Address, options: struct {
        exclude: ?[]const []const u8 = null,
        include: ?[]const []const u8 = null,
        gitignore: ?bool = null,
        noCache: ?bool = null,
    }) !Directory {
        var s = try self.selection.select(self.arena, "directory");
        if (options.exclude) |__v| s = try s.arg(self.arena, "exclude", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.include) |__v| s = try s.arg(self.arena, "include", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.gitignore) |__v| s = try s.arg(self.arena, "gitignore", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.noCache) |__v| s = try s.arg(self.arena, "noCache", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Load a file from the address.
    pub fn file(self: Address, options: struct {
        exclude: ?[]const []const u8 = null,
        include: ?[]const []const u8 = null,
        gitignore: ?bool = null,
        noCache: ?bool = null,
    }) !File {
        var s = try self.selection.select(self.arena, "file");
        if (options.exclude) |__v| s = try s.arg(self.arena, "exclude", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.include) |__v| s = try s.arg(self.arena, "include", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.gitignore) |__v| s = try s.arg(self.arena, "gitignore", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.noCache) |__v| s = try s.arg(self.arena, "noCache", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Load a git ref (branch, tag or commit) from the address.
    pub fn gitRef(self: Address) !GitRef {
        const s = try self.selection.select(self.arena, "gitRef");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Load a git repository from the address.
    pub fn gitRepository(self: Address) !GitRepository {
        const s = try self.selection.select(self.arena, "gitRepository");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// A unique identifier for this Address.
    pub fn id(self: Address) !AddressID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// Load a secret from the address.
    pub fn secret(self: Address) !Secret {
        const s = try self.selection.select(self.arena, "secret");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Load a service from the address.
    pub fn service(self: Address) !Service {
        const s = try self.selection.select(self.arena, "service");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Load a local socket from the address.
    pub fn socket(self: Address) !Socket {
        const s = try self.selection.select(self.arena, "socket");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The address value
    pub fn value(self: Address) ![]u8 {
        const s = try self.selection.select(self.arena, "value");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Load a volume from the address.
    pub fn volume(self: Address) !Volume {
        const s = try self.selection.select(self.arena, "volume");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

pub const Binding = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// Retrieve the binding value, as type Address
    pub fn asAddress(self: Binding) !Address {
        const s = try self.selection.select(self.arena, "asAddress");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type CacheVolume
    pub fn asCacheVolume(self: Binding) !CacheVolume {
        const s = try self.selection.select(self.arena, "asCacheVolume");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type Changeset
    pub fn asChangeset(self: Binding) !Changeset {
        const s = try self.selection.select(self.arena, "asChangeset");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type Check
    pub fn asCheck(self: Binding) !Check {
        const s = try self.selection.select(self.arena, "asCheck");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type CheckGroup
    pub fn asCheckGroup(self: Binding) !CheckGroup {
        const s = try self.selection.select(self.arena, "asCheckGroup");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type Cloud
    pub fn asCloud(self: Binding) !Cloud {
        const s = try self.selection.select(self.arena, "asCloud");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type Container
    pub fn asContainer(self: Binding) !Container {
        const s = try self.selection.select(self.arena, "asContainer");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type DiffStat
    pub fn asDiffStat(self: Binding) !DiffStat {
        const s = try self.selection.select(self.arena, "asDiffStat");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type Directory
    pub fn asDirectory(self: Binding) !Directory {
        const s = try self.selection.select(self.arena, "asDirectory");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type Env
    pub fn asEnv(self: Binding) !Env {
        const s = try self.selection.select(self.arena, "asEnv");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type EnvFile
    pub fn asEnvFile(self: Binding) !EnvFile {
        const s = try self.selection.select(self.arena, "asEnvFile");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type File
    pub fn asFile(self: Binding) !File {
        const s = try self.selection.select(self.arena, "asFile");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type Generator
    pub fn asGenerator(self: Binding) !Generator {
        const s = try self.selection.select(self.arena, "asGenerator");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type GeneratorGroup
    pub fn asGeneratorGroup(self: Binding) !GeneratorGroup {
        const s = try self.selection.select(self.arena, "asGeneratorGroup");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type GitRef
    pub fn asGitRef(self: Binding) !GitRef {
        const s = try self.selection.select(self.arena, "asGitRef");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type GitRepository
    pub fn asGitRepository(self: Binding) !GitRepository {
        const s = try self.selection.select(self.arena, "asGitRepository");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type HTTPState
    pub fn asHTTPState(self: Binding) !HTTPState {
        const s = try self.selection.select(self.arena, "asHTTPState");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type JSONValue
    pub fn asJSONValue(self: Binding) !JSONValue {
        const s = try self.selection.select(self.arena, "asJSONValue");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type Module
    pub fn asModule(self: Binding) !Module {
        const s = try self.selection.select(self.arena, "asModule");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type ModuleConfigClient
    pub fn asModuleConfigClient(self: Binding) !ModuleConfigClient {
        const s = try self.selection.select(self.arena, "asModuleConfigClient");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type ModuleSource
    pub fn asModuleSource(self: Binding) !ModuleSource {
        const s = try self.selection.select(self.arena, "asModuleSource");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type SearchResult
    pub fn asSearchResult(self: Binding) !SearchResult {
        const s = try self.selection.select(self.arena, "asSearchResult");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type SearchSubmatch
    pub fn asSearchSubmatch(self: Binding) !SearchSubmatch {
        const s = try self.selection.select(self.arena, "asSearchSubmatch");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type Secret
    pub fn asSecret(self: Binding) !Secret {
        const s = try self.selection.select(self.arena, "asSecret");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type Service
    pub fn asService(self: Binding) !Service {
        const s = try self.selection.select(self.arena, "asService");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type Socket
    pub fn asSocket(self: Binding) !Socket {
        const s = try self.selection.select(self.arena, "asSocket");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type Stat
    pub fn asStat(self: Binding) !?Stat {
        const s = try self.selection.select(self.arena, "asStat");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Returns the binding's string value
    pub fn asString(self: Binding) !?[]u8 {
        const s = try self.selection.select(self.arena, "asString");
        return try executeLeaf(?[]u8, self.allocator, s, self.gql);
    }

    /// Retrieve the binding value, as type Up
    pub fn asUp(self: Binding) !Up {
        const s = try self.selection.select(self.arena, "asUp");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type UpGroup
    pub fn asUpGroup(self: Binding) !UpGroup {
        const s = try self.selection.select(self.arena, "asUpGroup");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type Volume
    pub fn asVolume(self: Binding) !Volume {
        const s = try self.selection.select(self.arena, "asVolume");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieve the binding value, as type Workspace
    pub fn asWorkspace(self: Binding) !Workspace {
        const s = try self.selection.select(self.arena, "asWorkspace");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Returns the digest of the binding value
    pub fn digest(self: Binding) ![]u8 {
        const s = try self.selection.select(self.arena, "digest");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// A unique identifier for this Binding.
    pub fn id(self: Binding) !BindingID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// Returns true if the binding is null
    pub fn isNull(self: Binding) !bool {
        const s = try self.selection.select(self.arena, "isNull");
        return try executeLeaf(bool, self.allocator, s, self.gql);
    }

    /// Returns the binding name
    pub fn name(self: Binding) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Returns the binding type
    pub fn typeName(self: Binding) ![]u8 {
        const s = try self.selection.select(self.arena, "typeName");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

};

/// A directory whose contents persist across runs.
pub const CacheVolume = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// A unique identifier for this CacheVolume.
    pub fn id(self: CacheVolume) !CacheVolumeID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

};

/// A comparison between two directories representing changes that can be applied.
pub const Changeset = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// Files and directories that were added in the newer directory.
    pub fn addedPaths(self: Changeset) ![]const []u8 {
        const s = try self.selection.select(self.arena, "addedPaths");
        return try executeLeaf([]const []u8, self.allocator, s, self.gql);
    }

    /// The newer/upper snapshot.
    pub fn after(self: Changeset) !Directory {
        const s = try self.selection.select(self.arena, "after");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return a Git-compatible patch of the changes
    pub fn asPatch(self: Changeset) !File {
        const s = try self.selection.select(self.arena, "asPatch");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The older/lower snapshot to compare against.
    pub fn before(self: Changeset) !Directory {
        const s = try self.selection.select(self.arena, "before");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Structured per-path diff statistics (kind and line counts) for this changeset.
    pub fn diffStats(self: Changeset) ![]const DiffStat {
        const s = try self.selection.select(self.arena, "diffStats");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(DiffStat, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(DiffStat, self, "DiffStat", __id);
        return __out;
    }

    /// Applies the diff represented by this changeset to a path on the host.
    pub fn @"export"(self: Changeset, path: []const u8) ![]u8 {
        var s = try self.selection.select(self.arena, "export");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// A unique identifier for this Changeset.
    pub fn id(self: Changeset) !ChangesetID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// Returns true if the changeset is empty (i.e. there are no changes).
    pub fn isEmpty(self: Changeset) !bool {
        const s = try self.selection.select(self.arena, "isEmpty");
        return try executeLeaf(bool, self.allocator, s, self.gql);
    }

    /// Return a snapshot containing only the created and modified files
    pub fn layer(self: Changeset) !Directory {
        const s = try self.selection.select(self.arena, "layer");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Files and directories that existed before and were updated in the newer directory.
    pub fn modifiedPaths(self: Changeset) ![]const []u8 {
        const s = try self.selection.select(self.arena, "modifiedPaths");
        return try executeLeaf([]const []u8, self.allocator, s, self.gql);
    }

    /// Files and directories that were removed. Directories are indicated by a trailing slash, and their child paths are not included.
    pub fn removedPaths(self: Changeset) ![]const []u8 {
        const s = try self.selection.select(self.arena, "removedPaths");
        return try executeLeaf([]const []u8, self.allocator, s, self.gql);
    }

    /// Force evaluation in the engine.
    pub fn sync(self: Changeset) !Changeset {
        const s = try self.selection.select(self.arena, "sync");
        const __id = try executeLeaf([]const u8, self.allocator, s, self.gql);
        defer self.allocator.free(__id);
        return try loadNode(Changeset, self, "Changeset", __id);
    }

    /// Add changes to an existing changeset
    /// 
    /// By default the operation will fail in case of conflicts, for instance a file modified in both changesets. The behavior can be adjusted using onConflict argument
    pub fn withChangeset(self: Changeset, changes: Changeset, options: struct {
        /// What to do on a merge conflict
        onConflict: ?ChangesetMergeConflict = null,
    }) !Changeset {
        var s = try self.selection.select(self.arena, "withChangeset");
        var __id_changes = try changes.id();
        defer __id_changes.deinit(self.allocator);
        s = try s.arg(self.arena, "changes", .{ .eager = try qb.serializeValue(self.arena, __id_changes) });
        if (options.onConflict) |__v| s = try s.arg(self.arena, "onConflict", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Add changes from multiple changesets using git octopus merge strategy
    /// 
    /// This is more efficient than chaining multiple withChangeset calls when merging many changesets.
    /// 
    /// Only FAIL and FAIL_EARLY conflict strategies are supported (octopus merge cannot use -X ours/theirs).
    pub fn withChangesets(self: Changeset, changes: []const Changeset, options: struct {
        /// What to do on a merge conflict
        onConflict: ?ChangesetsMergeConflict = null,
    }) !Changeset {
        var s = try self.selection.select(self.arena, "withChangesets");
        const __ids_changes = try self.arena.alloc([]const u8, changes.len);
        for (changes, 0..) |__o, __i| {
            var __id = try __o.id();
            defer __id.deinit(self.allocator);
            __ids_changes[__i] = try self.arena.dupe(u8, __id.value);
        }
        s = try s.arg(self.arena, "changes", .{ .eager = try qb.serializeValue(self.arena, __ids_changes) });
        if (options.onConflict) |__v| s = try s.arg(self.arena, "onConflict", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

pub const Check = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// The type of check: 'check' for annotated checks, 'generate' for generate-as-checks
    pub fn checkType(self: Check) ![]u8 {
        const s = try self.selection.select(self.arena, "checkType");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Whether the check completed
    pub fn completed(self: Check) !bool {
        const s = try self.selection.select(self.arena, "completed");
        return try executeLeaf(bool, self.allocator, s, self.gql);
    }

    /// The description of the check
    pub fn description(self: Check) ![]u8 {
        const s = try self.selection.select(self.arena, "description");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// If the check failed, this is the error
    pub fn @"error"(self: Check) !?Error {
        const s = try self.selection.select(self.arena, "error");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// A unique identifier for this Check.
    pub fn id(self: Check) !CheckID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// Return the fully qualified name of the check
    pub fn name(self: Check) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The original module in which the check has been defined
    pub fn originalModule(self: Check) !Module {
        const s = try self.selection.select(self.arena, "originalModule");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Whether the check passed
    pub fn passed(self: Check) !bool {
        const s = try self.selection.select(self.arena, "passed");
        return try executeLeaf(bool, self.allocator, s, self.gql);
    }

    /// The path of the check within its module
    pub fn path(self: Check) ![]const []u8 {
        const s = try self.selection.select(self.arena, "path");
        return try executeLeaf([]const []u8, self.allocator, s, self.gql);
    }

    /// An emoji representing the result of the check
    pub fn resultEmoji(self: Check) ![]u8 {
        const s = try self.selection.select(self.arena, "resultEmoji");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Execute the check
    pub fn run(self: Check) !Check {
        const s = try self.selection.select(self.arena, "run");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

pub const CheckGroup = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// A unique identifier for this CheckGroup.
    pub fn id(self: CheckGroup) !CheckGroupID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// Return a list of individual checks and their details
    pub fn list(self: CheckGroup) ![]const Check {
        const s = try self.selection.select(self.arena, "list");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(Check, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(Check, self, "Check", __id);
        return __out;
    }

    /// Generate a markdown report
    pub fn report(self: CheckGroup) !File {
        const s = try self.selection.select(self.arena, "report");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Execute all selected checks
    pub fn run(self: CheckGroup, options: struct {
        /// If true, stop running checks as soon as any check fails.
        failFast: ?bool = null,
    }) !CheckGroup {
        var s = try self.selection.select(self.arena, "run");
        if (options.failFast) |__v| s = try s.arg(self.arena, "failFast", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

/// An internal persistent filesync mirror.
pub const ClientFilesyncMirror = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// A unique identifier for this ClientFilesyncMirror.
    pub fn id(self: ClientFilesyncMirror) !ClientFilesyncMirrorID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

};

/// Dagger Cloud configuration and state
pub const Cloud = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// A unique identifier for this Cloud.
    pub fn id(self: Cloud) !CloudID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The trace URL for the current session
    pub fn traceURL(self: Cloud) ![]u8 {
        const s = try self.selection.select(self.arena, "traceURL");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

};

/// An OCI-compatible container, also known as a Docker container.
pub const Container = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// Turn the container into a Service.
    /// 
    /// Be sure to set any exposed ports before this conversion.
    pub fn asService(self: Container, options: struct {
        /// Command to run instead of the container's default command (e.g., ["go", "run", "main.go"]).
        /// 
        /// If empty, the container's default command is used.
        args: ?[]const []const u8 = null,
        /// If the container has an entrypoint, prepend it to the args.
        useEntrypoint: ?bool = null,
        /// Provides Dagger access to the executed command.
        experimentalPrivilegedNesting: ?bool = null,
        /// Execute the command with all root capabilities. This is similar to running a command with "sudo" or executing "docker run" with the "--privileged" flag. Containerization does not provide any security guarantees when using this option. It should only be used when absolutely necessary and only with trusted commands.
        insecureRootCapabilities: ?bool = null,
        /// Replace "${VAR}" or "$VAR" in the args according to the current environment variables defined in the container (e.g. "/$VAR/foo").
        expand: ?bool = null,
        /// If set, skip the automatic init process injected into containers by default.
        /// 
        /// This should only be used if the user requires that their exec process be the pid 1 process in the container. Otherwise it may result in unexpected behavior.
        noInit: ?bool = null,
    }) !Service {
        var s = try self.selection.select(self.arena, "asService");
        if (options.args) |__v| s = try s.arg(self.arena, "args", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.useEntrypoint) |__v| s = try s.arg(self.arena, "useEntrypoint", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.experimentalPrivilegedNesting) |__v| s = try s.arg(self.arena, "experimentalPrivilegedNesting", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.insecureRootCapabilities) |__v| s = try s.arg(self.arena, "insecureRootCapabilities", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.noInit) |__v| s = try s.arg(self.arena, "noInit", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Package the container state as an OCI image, and return it as a tar archive
    pub fn asTarball(self: Container, options: struct {
        /// Identifiers for other platform specific containers.
        /// 
        /// Used for multi-platform images.
        platformVariants: ?[]const Container = null,
        /// Force each layer of the image to use the specified compression algorithm.
        /// 
        /// If this is unset, then if a layer already has a compressed blob in the engine's cache, that will be used (this can result in a mix of compression algorithms for different layers). If this is unset and a layer has no compressed blob in the engine's cache, then it will be compressed using Gzip.
        forcedCompression: ?ImageLayerCompression = null,
        /// Use the specified media types for the image's layers.
        /// 
        /// Defaults to OCI, which is largely compatible with most recent container runtimes, but Docker may be needed for older runtimes without OCI support.
        mediaTypes: ?ImageMediaTypes = null,
    }) !File {
        var s = try self.selection.select(self.arena, "asTarball");
        if (options.platformVariants) |__arg| {
            const __ids = try self.arena.alloc([]const u8, __arg.len);
            for (__arg, 0..) |__o, __i| {
                var __id = try __o.id();
                defer __id.deinit(self.allocator);
                __ids[__i] = try self.arena.dupe(u8, __id.value);
            }
            s = try s.arg(self.arena, "platformVariants", .{ .eager = try qb.serializeValue(self.arena, __ids) });
        }
        if (options.forcedCompression) |__v| s = try s.arg(self.arena, "forcedCompression", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.mediaTypes) |__v| s = try s.arg(self.arena, "mediaTypes", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The combined buffered standard output and standard error stream of the last executed command
    /// 
    /// Returns an error if no command was executed
    pub fn combinedOutput(self: Container) ![]u8 {
        const s = try self.selection.select(self.arena, "combinedOutput");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Return the container's default arguments.
    pub fn defaultArgs(self: Container) ![]const []u8 {
        const s = try self.selection.select(self.arena, "defaultArgs");
        return try executeLeaf([]const []u8, self.allocator, s, self.gql);
    }

    /// Retrieve a directory from the container's root filesystem
    /// 
    /// Mounts are included.
    pub fn directory(self: Container, path: []const u8, options: struct {
        /// Replace "${VAR}" or "$VAR" in the value of path according to the current environment variables defined in the container (e.g. "/$VAR/foo").
        expand: ?bool = null,
    }) !Directory {
        var s = try self.selection.select(self.arena, "directory");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this container's configured docker healthcheck.
    pub fn dockerHealthcheck(self: Container) !?HealthcheckConfig {
        const s = try self.selection.select(self.arena, "dockerHealthcheck");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return the container's OCI entrypoint.
    pub fn entrypoint(self: Container) ![]const []u8 {
        const s = try self.selection.select(self.arena, "entrypoint");
        return try executeLeaf([]const []u8, self.allocator, s, self.gql);
    }

    /// Retrieves the value of the specified persistent environment variable.
    pub fn envVariable(self: Container, name: []const u8) !?[]u8 {
        var s = try self.selection.select(self.arena, "envVariable");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        return try executeLeaf(?[]u8, self.allocator, s, self.gql);
    }

    /// Retrieves the list of persistent environment variables configured on the container.
    pub fn envVariables(self: Container) ![]const EnvVariable {
        const s = try self.selection.select(self.arena, "envVariables");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(EnvVariable, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(EnvVariable, self, "EnvVariable", __id);
        return __out;
    }

    /// check if a file or directory exists
    pub fn exists(self: Container, path: []const u8, options: struct {
        /// If specified, also validate the type of file (e.g. "REGULAR_TYPE", "DIRECTORY_TYPE", or "SYMLINK_TYPE").
        expectedType: ?ExistsType = null,
        /// If specified, do not follow symlinks.
        doNotFollowSymlinks: ?bool = null,
        /// Replace "${VAR}" or "$VAR" in the value of path according to the current environment variables defined in the container (e.g. "/$VAR/foo").
        expand: ?bool = null,
    }) !bool {
        var s = try self.selection.select(self.arena, "exists");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        if (options.expectedType) |__v| s = try s.arg(self.arena, "expectedType", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.doNotFollowSymlinks) |__v| s = try s.arg(self.arena, "doNotFollowSymlinks", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return try executeLeaf(bool, self.allocator, s, self.gql);
    }

    /// The exit code of the last executed command
    /// 
    /// Returns an error if no command was executed
    pub fn exitCode(self: Container) !i64 {
        const s = try self.selection.select(self.arena, "exitCode");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

    /// EXPERIMENTAL API! Subject to change/removal at any time.
    /// 
    /// Configures all available GPUs on the host to be accessible to this container.
    /// 
    /// This currently works for Nvidia devices only.
    pub fn experimentalWithAllGPUs(self: Container) !Container {
        const s = try self.selection.select(self.arena, "experimentalWithAllGPUs");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// EXPERIMENTAL API! Subject to change/removal at any time.
    /// 
    /// Configures the provided list of devices to be accessible to this container.
    /// 
    /// This currently works for Nvidia devices only.
    pub fn experimentalWithGPU(self: Container, devices: []const []const u8) !Container {
        var s = try self.selection.select(self.arena, "experimentalWithGPU");
        s = try s.arg(self.arena, "devices", .{ .eager = try qb.serializeValue(self.arena, devices) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Writes the container as an OCI tarball to the destination file path on the host.
    /// 
    /// It can also export platform variants.
    pub fn @"export"(self: Container, path: []const u8, options: struct {
        /// Identifiers for other platform specific containers.
        /// 
        /// Used for multi-platform image.
        platformVariants: ?[]const Container = null,
        /// Force each layer of the exported image to use the specified compression algorithm.
        /// 
        /// If this is unset, then if a layer already has a compressed blob in the engine's cache, that will be used (this can result in a mix of compression algorithms for different layers). If this is unset and a layer has no compressed blob in the engine's cache, then it will be compressed using Gzip.
        forcedCompression: ?ImageLayerCompression = null,
        /// Use the specified media types for the exported image's layers.
        /// 
        /// Defaults to OCI, which is largely compatible with most recent container runtimes, but Docker may be needed for older runtimes without OCI support.
        mediaTypes: ?ImageMediaTypes = null,
        /// Replace "${VAR}" or "$VAR" in the value of path according to the current environment variables defined in the container (e.g. "/$VAR/foo").
        expand: ?bool = null,
    }) ![]u8 {
        var s = try self.selection.select(self.arena, "export");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        if (options.platformVariants) |__arg| {
            const __ids = try self.arena.alloc([]const u8, __arg.len);
            for (__arg, 0..) |__o, __i| {
                var __id = try __o.id();
                defer __id.deinit(self.allocator);
                __ids[__i] = try self.arena.dupe(u8, __id.value);
            }
            s = try s.arg(self.arena, "platformVariants", .{ .eager = try qb.serializeValue(self.arena, __ids) });
        }
        if (options.forcedCompression) |__v| s = try s.arg(self.arena, "forcedCompression", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.mediaTypes) |__v| s = try s.arg(self.arena, "mediaTypes", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Exports the container as an image to the host's container image store.
    pub fn exportImage(self: Container, name: []const u8, options: struct {
        /// Identifiers for other platform specific containers.
        /// 
        /// Used for multi-platform image.
        platformVariants: ?[]const Container = null,
        /// Force each layer of the exported image to use the specified compression algorithm.
        /// 
        /// If this is unset, then if a layer already has a compressed blob in the engine's cache, that will be used (this can result in a mix of compression algorithms for different layers). If this is unset and a layer has no compressed blob in the engine's cache, then it will be compressed using Gzip.
        forcedCompression: ?ImageLayerCompression = null,
        /// Use the specified media types for the exported image's layers.
        /// 
        /// Defaults to OCI, which is largely compatible with most recent container runtimes, but Docker may be needed for older runtimes without OCI support.
        mediaTypes: ?ImageMediaTypes = null,
    }) !void {
        var s = try self.selection.select(self.arena, "exportImage");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        if (options.platformVariants) |__arg| {
            const __ids = try self.arena.alloc([]const u8, __arg.len);
            for (__arg, 0..) |__o, __i| {
                var __id = try __o.id();
                defer __id.deinit(self.allocator);
                __ids[__i] = try self.arena.dupe(u8, __id.value);
            }
            s = try s.arg(self.arena, "platformVariants", .{ .eager = try qb.serializeValue(self.arena, __ids) });
        }
        if (options.forcedCompression) |__v| s = try s.arg(self.arena, "forcedCompression", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.mediaTypes) |__v| s = try s.arg(self.arena, "mediaTypes", .{ .eager = try qb.serializeValue(self.arena, __v) });
        _ = try executeLeaf(void, self.allocator, s, self.gql);
    }

    /// Retrieves the list of exposed ports.
    /// 
    /// This includes ports already exposed by the image, even if not explicitly added with dagger.
    pub fn exposedPorts(self: Container) ![]const Port {
        const s = try self.selection.select(self.arena, "exposedPorts");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(Port, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(Port, self, "Port", __id);
        return __out;
    }

    /// Retrieves a file at the given path.
    /// 
    /// Mounts are included.
    pub fn file(self: Container, path: []const u8, options: struct {
        /// Replace "${VAR}" or "$VAR" in the value of path according to the current environment variables defined in the container (e.g. "/$VAR/foo.txt").
        expand: ?bool = null,
    }) !File {
        var s = try self.selection.select(self.arena, "file");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Download a container image, and apply it to the container state. All previous state will be lost.
    pub fn from(self: Container, address: []const u8, options: struct {
        /// Service to use as the registry endpoint for the image address.
        /// 
        /// The service will be started only for this pull.
        registryService: ?Service = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "from");
        s = try s.arg(self.arena, "address", .{ .eager = try qb.serializeValue(self.arena, address) });
        if (options.registryService) |__v| {
            var __id = try __v.id();
            defer __id.deinit(self.allocator);
            s = try s.arg(self.arena, "registryService", .{ .eager = try qb.serializeValue(self.arena, __id) });
        }
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// A unique identifier for this Container.
    pub fn id(self: Container) !ContainerID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The unique image reference which can only be retrieved immediately after the 'Container.From' call.
    pub fn imageRef(self: Container) ![]u8 {
        const s = try self.selection.select(self.arena, "imageRef");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Reads the container from an OCI tarball.
    pub fn import(self: Container, source: File, options: struct {
        /// Identifies the tag to import from the archive, if the archive bundles multiple tags.
        tag: ?[]const u8 = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "import");
        var __id_source = try source.id();
        defer __id_source.deinit(self.allocator);
        s = try s.arg(self.arena, "source", .{ .eager = try qb.serializeValue(self.arena, __id_source) });
        if (options.tag) |__v| s = try s.arg(self.arena, "tag", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves the value of the specified label.
    pub fn label(self: Container, name: []const u8) !?[]u8 {
        var s = try self.selection.select(self.arena, "label");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        return try executeLeaf(?[]u8, self.allocator, s, self.gql);
    }

    /// Retrieves the list of labels passed to container.
    pub fn labels(self: Container) ![]const Label {
        const s = try self.selection.select(self.arena, "labels");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(Label, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(Label, self, "Label", __id);
        return __out;
    }

    /// Retrieves the list of paths where a directory is mounted.
    pub fn mounts(self: Container) ![]const []u8 {
        const s = try self.selection.select(self.arena, "mounts");
        return try executeLeaf([]const []u8, self.allocator, s, self.gql);
    }

    /// The platform this container executes and publishes as.
    pub fn platform(self: Container) !Platform {
        const s = try self.selection.select(self.arena, "platform");
        const __s = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = __s };
    }

    /// Package the container state as an OCI image, and publish it to a registry
    /// 
    /// Returns the fully qualified address of the published image, with digest
    pub fn publish(self: Container, address: []const u8, options: struct {
        /// Identifiers for other platform specific containers.
        /// 
        /// Used for multi-platform image.
        platformVariants: ?[]const Container = null,
        /// Force each layer of the published image to use the specified compression algorithm.
        /// 
        /// If this is unset, then if a layer already has a compressed blob in the engine's cache, that will be used (this can result in a mix of compression algorithms for different layers). If this is unset and a layer has no compressed blob in the engine's cache, then it will be compressed using Gzip.
        forcedCompression: ?ImageLayerCompression = null,
        /// Use the specified media types for the published image's layers.
        /// 
        /// Defaults to "OCI", which is compatible with most recent registries, but "Docker" may be needed for older registries without OCI support.
        mediaTypes: ?ImageMediaTypes = null,
        /// Service to use as the registry endpoint for the image address.
        /// 
        /// The service will be started only for this push.
        registryService: ?Service = null,
    }) ![]u8 {
        var s = try self.selection.select(self.arena, "publish");
        s = try s.arg(self.arena, "address", .{ .eager = try qb.serializeValue(self.arena, address) });
        if (options.platformVariants) |__arg| {
            const __ids = try self.arena.alloc([]const u8, __arg.len);
            for (__arg, 0..) |__o, __i| {
                var __id = try __o.id();
                defer __id.deinit(self.allocator);
                __ids[__i] = try self.arena.dupe(u8, __id.value);
            }
            s = try s.arg(self.arena, "platformVariants", .{ .eager = try qb.serializeValue(self.arena, __ids) });
        }
        if (options.forcedCompression) |__v| s = try s.arg(self.arena, "forcedCompression", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.mediaTypes) |__v| s = try s.arg(self.arena, "mediaTypes", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.registryService) |__v| {
            var __id = try __v.id();
            defer __id.deinit(self.allocator);
            s = try s.arg(self.arena, "registryService", .{ .eager = try qb.serializeValue(self.arena, __id) });
        }
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Return a snapshot of the container's root filesystem. The snapshot can be modified then written back using withRootfs. Use that method for filesystem modifications.
    pub fn rootfs(self: Container) !Directory {
        const s = try self.selection.select(self.arena, "rootfs");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return file status
    pub fn stat(self: Container, path: []const u8, options: struct {
        /// If specified, do not follow symlinks.
        doNotFollowSymlinks: ?bool = null,
    }) !?Stat {
        var s = try self.selection.select(self.arena, "stat");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        if (options.doNotFollowSymlinks) |__v| s = try s.arg(self.arena, "doNotFollowSymlinks", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The buffered standard error stream of the last executed command
    /// 
    /// Returns an error if no command was executed
    pub fn stderr(self: Container) ![]u8 {
        const s = try self.selection.select(self.arena, "stderr");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The buffered standard output stream of the last executed command
    /// 
    /// Returns an error if no command was executed
    pub fn stdout(self: Container) ![]u8 {
        const s = try self.selection.select(self.arena, "stdout");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Forces evaluation of the pipeline in the engine.
    /// 
    /// It doesn't run the default command if no exec has been set.
    pub fn sync(self: Container) !Container {
        const s = try self.selection.select(self.arena, "sync");
        const __id = try executeLeaf([]const u8, self.allocator, s, self.gql);
        defer self.allocator.free(__id);
        return try loadNode(Container, self, "Container", __id);
    }

    /// Opens an interactive terminal for this container using its configured default terminal command if not overridden by args (or sh as a fallback default).
    pub fn terminal(self: Container, options: struct {
        /// If set, override the container's default terminal command and invoke these command arguments instead.
        cmd: ?[]const []const u8 = null,
        /// Provides Dagger access to the executed command.
        experimentalPrivilegedNesting: ?bool = null,
        /// Execute the command with all root capabilities. This is similar to running a command with "sudo" or executing "docker run" with the "--privileged" flag. Containerization does not provide any security guarantees when using this option. It should only be used when absolutely necessary and only with trusted commands.
        insecureRootCapabilities: ?bool = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "terminal");
        if (options.cmd) |__v| s = try s.arg(self.arena, "cmd", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.experimentalPrivilegedNesting) |__v| s = try s.arg(self.arena, "experimentalPrivilegedNesting", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.insecureRootCapabilities) |__v| s = try s.arg(self.arena, "insecureRootCapabilities", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Starts a Service and creates a tunnel that forwards traffic from the caller's network to that service.
    /// 
    /// Be sure to set any exposed ports before calling this api.
    pub fn up(self: Container, options: struct {
        /// Bind each tunnel port to a random port on the host.
        random: ?bool = null,
        /// List of frontend/backend port mappings to forward.
        /// 
        /// Frontend is the port accepting traffic on the host, backend is the service port.
        ports: ?[]const PortForward = null,
        /// Command to run instead of the container's default command (e.g., ["go", "run", "main.go"]).
        /// 
        /// If empty, the container's default command is used.
        args: ?[]const []const u8 = null,
        /// If the container has an entrypoint, prepend it to the args.
        useEntrypoint: ?bool = null,
        /// Provides Dagger access to the executed command.
        experimentalPrivilegedNesting: ?bool = null,
        /// Execute the command with all root capabilities. This is similar to running a command with "sudo" or executing "docker run" with the "--privileged" flag. Containerization does not provide any security guarantees when using this option. It should only be used when absolutely necessary and only with trusted commands.
        insecureRootCapabilities: ?bool = null,
        /// Replace "${VAR}" or "$VAR" in the args according to the current environment variables defined in the container (e.g. "/$VAR/foo").
        expand: ?bool = null,
        /// If set, skip the automatic init process injected into containers by default.
        /// 
        /// This should only be used if the user requires that their exec process be the pid 1 process in the container. Otherwise it may result in unexpected behavior.
        noInit: ?bool = null,
    }) !void {
        var s = try self.selection.select(self.arena, "up");
        if (options.random) |__v| s = try s.arg(self.arena, "random", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.ports) |__v| s = try s.arg(self.arena, "ports", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.args) |__v| s = try s.arg(self.arena, "args", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.useEntrypoint) |__v| s = try s.arg(self.arena, "useEntrypoint", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.experimentalPrivilegedNesting) |__v| s = try s.arg(self.arena, "experimentalPrivilegedNesting", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.insecureRootCapabilities) |__v| s = try s.arg(self.arena, "insecureRootCapabilities", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.noInit) |__v| s = try s.arg(self.arena, "noInit", .{ .eager = try qb.serializeValue(self.arena, __v) });
        _ = try executeLeaf(void, self.allocator, s, self.gql);
    }

    /// Retrieves the user to be set for all commands.
    pub fn user(self: Container) ![]u8 {
        const s = try self.selection.select(self.arena, "user");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Retrieves this container plus the given OCI annotation.
    pub fn withAnnotation(self: Container, name: []const u8, value: []const u8) !Container {
        var s = try self.selection.select(self.arena, "withAnnotation");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, value) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Configures default arguments for future commands. Like CMD in Dockerfile.
    pub fn withDefaultArgs(self: Container, args: []const []const u8) !Container {
        var s = try self.selection.select(self.arena, "withDefaultArgs");
        s = try s.arg(self.arena, "args", .{ .eager = try qb.serializeValue(self.arena, args) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Set the default command to invoke for the container's terminal API.
    pub fn withDefaultTerminalCmd(self: Container, args: []const []const u8, options: struct {
        /// Provides Dagger access to the executed command.
        experimentalPrivilegedNesting: ?bool = null,
        /// Execute the command with all root capabilities. This is similar to running a command with "sudo" or executing "docker run" with the "--privileged" flag. Containerization does not provide any security guarantees when using this option. It should only be used when absolutely necessary and only with trusted commands.
        insecureRootCapabilities: ?bool = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withDefaultTerminalCmd");
        s = try s.arg(self.arena, "args", .{ .eager = try qb.serializeValue(self.arena, args) });
        if (options.experimentalPrivilegedNesting) |__v| s = try s.arg(self.arena, "experimentalPrivilegedNesting", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.insecureRootCapabilities) |__v| s = try s.arg(self.arena, "insecureRootCapabilities", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return a new container snapshot, with a directory added to its filesystem
    pub fn withDirectory(self: Container, path: []const u8, source: Directory, options: struct {
        /// Patterns to exclude in the written directory (e.g. ["node_modules/**", ".gitignore", ".git/"]).
        exclude: ?[]const []const u8 = null,
        /// Patterns to include in the written directory (e.g. ["*.go", "go.mod", "go.sum"]).
        include: ?[]const []const u8 = null,
        /// Apply .gitignore rules when writing the directory.
        gitignore: ?bool = null,
        /// A user:group to set for the directory and its contents.
        /// 
        /// The user and group can either be an ID (1000:1000) or a name (foo:bar).
        /// 
        /// If the group is omitted, it defaults to the same as the user.
        owner: ?[]const u8 = null,
        /// Replace "${VAR}" or "$VAR" in the value of path according to the current environment variables defined in the container (e.g. "/$VAR/foo").
        expand: ?bool = null,
        permissions: ?i64 = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withDirectory");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        var __id_source = try source.id();
        defer __id_source.deinit(self.allocator);
        s = try s.arg(self.arena, "source", .{ .eager = try qb.serializeValue(self.arena, __id_source) });
        if (options.exclude) |__v| s = try s.arg(self.arena, "exclude", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.include) |__v| s = try s.arg(self.arena, "include", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.gitignore) |__v| s = try s.arg(self.arena, "gitignore", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.owner) |__v| s = try s.arg(self.arena, "owner", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.permissions) |__v| s = try s.arg(self.arena, "permissions", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this container with the specificed docker healtcheck command set.
    pub fn withDockerHealthcheck(self: Container, args: []const []const u8, options: struct {
        /// When true, command must be a single element, which is run using the container's shell
        shell: ?bool = null,
        /// Interval between running healthcheck. Example: "30s"
        interval: ?[]const u8 = null,
        /// Healthcheck timeout. Example: "3s"
        timeout: ?[]const u8 = null,
        /// StartPeriod allows for failures during this initial startup period which do not count towards maximum number of retries. Example: "0s"
        startPeriod: ?[]const u8 = null,
        /// StartInterval configures the duration between checks during the startup phase. Example: "5s"
        startInterval: ?[]const u8 = null,
        /// The maximum number of consecutive failures before the container is marked as unhealthy. Example: "3"
        retries: ?i64 = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withDockerHealthcheck");
        s = try s.arg(self.arena, "args", .{ .eager = try qb.serializeValue(self.arena, args) });
        if (options.shell) |__v| s = try s.arg(self.arena, "shell", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.interval) |__v| s = try s.arg(self.arena, "interval", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.timeout) |__v| s = try s.arg(self.arena, "timeout", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.startPeriod) |__v| s = try s.arg(self.arena, "startPeriod", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.startInterval) |__v| s = try s.arg(self.arena, "startInterval", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.retries) |__v| s = try s.arg(self.arena, "retries", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Set an OCI-style entrypoint. It will be included in the container's OCI configuration. Note, withExec ignores the entrypoint by default.
    pub fn withEntrypoint(self: Container, args: []const []const u8, options: struct {
        /// Don't reset the default arguments when setting the entrypoint. By default it is reset, since entrypoint and default args are often tightly coupled.
        keepDefaultArgs: ?bool = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withEntrypoint");
        s = try s.arg(self.arena, "args", .{ .eager = try qb.serializeValue(self.arena, args) });
        if (options.keepDefaultArgs) |__v| s = try s.arg(self.arena, "keepDefaultArgs", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Export environment variables from an env-file to the container.
    pub fn withEnvFileVariables(self: Container, source: EnvFile) !Container {
        var s = try self.selection.select(self.arena, "withEnvFileVariables");
        var __id_source = try source.id();
        defer __id_source.deinit(self.allocator);
        s = try s.arg(self.arena, "source", .{ .eager = try qb.serializeValue(self.arena, __id_source) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Set a new environment variable in the container.
    pub fn withEnvVariable(self: Container, name: []const u8, value: []const u8, options: struct {
        /// Replace "${VAR}" or "$VAR" in the value according to the current environment variables defined in the container (e.g. "/opt/bin:$PATH").
        expand: ?bool = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withEnvVariable");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, value) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Raise an error.
    pub fn withError(self: Container, err: []const u8) !Container {
        var s = try self.selection.select(self.arena, "withError");
        s = try s.arg(self.arena, "err", .{ .eager = try qb.serializeValue(self.arena, err) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Execute a command in the container, and return a new snapshot of the container state after execution.
    pub fn withExec(self: Container, args: []const []const u8, options: struct {
        /// Apply the OCI entrypoint, if present, by prepending it to the args. Ignored by default.
        useEntrypoint: ?bool = null,
        /// Content to write to the command's standard input. Example: "Hello world")
        stdin: ?[]const u8 = null,
        /// Redirect the command's standard input from a file in the container. Example: "./stdin.txt"
        redirectStdin: ?[]const u8 = null,
        /// Redirect the command's standard output to a file in the container. Example: "./stdout.txt"
        redirectStdout: ?[]const u8 = null,
        /// Redirect the command's standard error to a file in the container. Example: "./stderr.txt"
        redirectStderr: ?[]const u8 = null,
        /// Exit codes this command is allowed to exit with without error
        expect: ?ReturnType = null,
        /// Provides Dagger access to the executed command.
        experimentalPrivilegedNesting: ?bool = null,
        /// Execute the command with all root capabilities. Like --privileged in Docker
        /// 
        /// DANGER: this grants the command full access to the host system. Only use when 1) you trust the command being executed and 2) you specifically need this level of access.
        insecureRootCapabilities: ?bool = null,
        /// Replace "${VAR}" or "$VAR" in the args according to the current environment variables defined in the container (e.g. "/$VAR/foo").
        expand: ?bool = null,
        /// Skip the automatic init process injected into containers by default.
        /// 
        /// Only use this if you specifically need the command to be pid 1 in the container. Otherwise it may result in unexpected behavior. If you're not sure, you don't need this.
        noInit: ?bool = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withExec");
        s = try s.arg(self.arena, "args", .{ .eager = try qb.serializeValue(self.arena, args) });
        if (options.useEntrypoint) |__v| s = try s.arg(self.arena, "useEntrypoint", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.stdin) |__v| s = try s.arg(self.arena, "stdin", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.redirectStdin) |__v| s = try s.arg(self.arena, "redirectStdin", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.redirectStdout) |__v| s = try s.arg(self.arena, "redirectStdout", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.redirectStderr) |__v| s = try s.arg(self.arena, "redirectStderr", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.expect) |__v| s = try s.arg(self.arena, "expect", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.experimentalPrivilegedNesting) |__v| s = try s.arg(self.arena, "experimentalPrivilegedNesting", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.insecureRootCapabilities) |__v| s = try s.arg(self.arena, "insecureRootCapabilities", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.noInit) |__v| s = try s.arg(self.arena, "noInit", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Expose a network port. Like EXPOSE in Dockerfile (but with healthcheck support)
    /// 
    /// Exposed ports serve two purposes:
    /// 
    /// - For health checks and introspection, when running services
    /// 
    /// - For setting the EXPOSE OCI field when publishing the container
    pub fn withExposedPort(self: Container, port: i64, options: struct {
        /// Network protocol. Example: "tcp"
        protocol: ?NetworkProtocol = null,
        /// Port description. Example: "payment API endpoint"
        description: ?[]const u8 = null,
        /// Skip the health check when run as a service.
        experimentalSkipHealthcheck: ?bool = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withExposedPort");
        s = try s.arg(self.arena, "port", .{ .eager = try qb.serializeValue(self.arena, port) });
        if (options.protocol) |__v| s = try s.arg(self.arena, "protocol", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.description) |__v| s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.experimentalSkipHealthcheck) |__v| s = try s.arg(self.arena, "experimentalSkipHealthcheck", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return a container snapshot with a file added
    pub fn withFile(self: Container, path: []const u8, source: File, options: struct {
        /// Permissions of the new file. Example: 0600
        permissions: ?i64 = null,
        /// A user:group to set for the file.
        /// 
        /// The user and group can either be an ID (1000:1000) or a name (foo:bar).
        /// 
        /// If the group is omitted, it defaults to the same as the user.
        owner: ?[]const u8 = null,
        /// Replace "${VAR}" or "$VAR" in the value of path according to the current environment variables defined in the container (e.g. "/$VAR/foo.txt").
        expand: ?bool = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withFile");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        var __id_source = try source.id();
        defer __id_source.deinit(self.allocator);
        s = try s.arg(self.arena, "source", .{ .eager = try qb.serializeValue(self.arena, __id_source) });
        if (options.permissions) |__v| s = try s.arg(self.arena, "permissions", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.owner) |__v| s = try s.arg(self.arena, "owner", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this container plus the contents of the given files copied to the given path.
    pub fn withFiles(self: Container, path: []const u8, sources: []const File, options: struct {
        /// Permission given to the copied files (e.g., 0600).
        permissions: ?i64 = null,
        /// A user:group to set for the files.
        /// 
        /// The user and group can either be an ID (1000:1000) or a name (foo:bar).
        /// 
        /// If the group is omitted, it defaults to the same as the user.
        owner: ?[]const u8 = null,
        /// Replace "${VAR}" or "$VAR" in the value of path according to the current environment variables defined in the container (e.g. "/$VAR/foo.txt").
        expand: ?bool = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withFiles");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        const __ids_sources = try self.arena.alloc([]const u8, sources.len);
        for (sources, 0..) |__o, __i| {
            var __id = try __o.id();
            defer __id.deinit(self.allocator);
            __ids_sources[__i] = try self.arena.dupe(u8, __id.value);
        }
        s = try s.arg(self.arena, "sources", .{ .eager = try qb.serializeValue(self.arena, __ids_sources) });
        if (options.permissions) |__v| s = try s.arg(self.arena, "permissions", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.owner) |__v| s = try s.arg(self.arena, "owner", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this container plus the given label.
    pub fn withLabel(self: Container, name: []const u8, value: []const u8) !Container {
        var s = try self.selection.select(self.arena, "withLabel");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, value) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this container plus a cache volume mounted at the given path.
    pub fn withMountedCache(self: Container, path: []const u8, cache: CacheVolume, options: struct {
        /// Identifier of the directory to use as the cache volume's root.
        source: ?Directory = null,
        /// Sharing mode of the cache volume.
        sharing: ?CacheSharingMode = null,
        /// A user:group to set for the mounted cache directory.
        /// 
        /// Note that this changes the ownership of the specified mount along with the initial filesystem provided by source (if any). It does not have any effect if/when the cache has already been created.
        /// 
        /// The user and group can either be an ID (1000:1000) or a name (foo:bar).
        /// 
        /// If the group is omitted, it defaults to the same as the user.
        owner: ?[]const u8 = null,
        /// Replace "${VAR}" or "$VAR" in the value of path according to the current environment variables defined in the container (e.g. "/$VAR/foo").
        expand: ?bool = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withMountedCache");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        var __id_cache = try cache.id();
        defer __id_cache.deinit(self.allocator);
        s = try s.arg(self.arena, "cache", .{ .eager = try qb.serializeValue(self.arena, __id_cache) });
        if (options.source) |__v| {
            var __id = try __v.id();
            defer __id.deinit(self.allocator);
            s = try s.arg(self.arena, "source", .{ .eager = try qb.serializeValue(self.arena, __id) });
        }
        if (options.sharing) |__v| s = try s.arg(self.arena, "sharing", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.owner) |__v| s = try s.arg(self.arena, "owner", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this container plus a directory mounted at the given path.
    pub fn withMountedDirectory(self: Container, path: []const u8, source: Directory, options: struct {
        /// A user:group to set for the mounted directory and its contents.
        /// 
        /// The user and group can either be an ID (1000:1000) or a name (foo:bar).
        /// 
        /// If the group is omitted, it defaults to the same as the user.
        owner: ?[]const u8 = null,
        /// Mount the directory read-only.
        readOnly: ?bool = null,
        /// Replace "${VAR}" or "$VAR" in the value of path according to the current environment variables defined in the container (e.g. "/$VAR/foo").
        expand: ?bool = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withMountedDirectory");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        var __id_source = try source.id();
        defer __id_source.deinit(self.allocator);
        s = try s.arg(self.arena, "source", .{ .eager = try qb.serializeValue(self.arena, __id_source) });
        if (options.owner) |__v| s = try s.arg(self.arena, "owner", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.readOnly) |__v| s = try s.arg(self.arena, "readOnly", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this container plus a file mounted at the given path.
    pub fn withMountedFile(self: Container, path: []const u8, source: File, options: struct {
        /// A user or user:group to set for the mounted file.
        /// 
        /// The user and group can either be an ID (1000:1000) or a name (foo:bar).
        /// 
        /// If the group is omitted, it defaults to the same as the user.
        owner: ?[]const u8 = null,
        /// Replace "${VAR}" or "$VAR" in the value of path according to the current environment variables defined in the container (e.g. "/$VAR/foo.txt").
        expand: ?bool = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withMountedFile");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        var __id_source = try source.id();
        defer __id_source.deinit(self.allocator);
        s = try s.arg(self.arena, "source", .{ .eager = try qb.serializeValue(self.arena, __id_source) });
        if (options.owner) |__v| s = try s.arg(self.arena, "owner", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this container plus a secret mounted into a file at the given path.
    pub fn withMountedSecret(self: Container, path: []const u8, source: Secret, options: struct {
        /// A user:group to set for the mounted secret.
        /// 
        /// The user and group can either be an ID (1000:1000) or a name (foo:bar).
        /// 
        /// If the group is omitted, it defaults to the same as the user.
        owner: ?[]const u8 = null,
        /// Permission given to the mounted secret (e.g., 0600).
        /// 
        /// This option requires an owner to be set to be active.
        mode: ?i64 = null,
        /// Replace "${VAR}" or "$VAR" in the value of path according to the current environment variables defined in the container (e.g. "/$VAR/foo").
        expand: ?bool = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withMountedSecret");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        var __id_source = try source.id();
        defer __id_source.deinit(self.allocator);
        s = try s.arg(self.arena, "source", .{ .eager = try qb.serializeValue(self.arena, __id_source) });
        if (options.owner) |__v| s = try s.arg(self.arena, "owner", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.mode) |__v| s = try s.arg(self.arena, "mode", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this container plus a temporary directory mounted at the given path. Any writes will be ephemeral to a single withExec call; they will not be persisted to subsequent withExecs.
    pub fn withMountedTemp(self: Container, path: []const u8, options: struct {
        /// Size of the temporary directory in bytes.
        size: ?i64 = null,
        /// Replace "${VAR}" or "$VAR" in the value of path according to the current environment variables defined in the container (e.g. "/$VAR/foo").
        expand: ?bool = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withMountedTemp");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        if (options.size) |__v| s = try s.arg(self.arena, "size", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this container plus a volume mounted at the given path.
    pub fn withMountedVolume(self: Container, path: []const u8, volume: Volume, options: struct {
        /// Mount the volume read-only.
        readOnly: ?bool = null,
        /// Replace "${VAR}" or "$VAR" in the value of path according to the current environment variables defined in the container (e.g. "/$VAR/foo").
        expand: ?bool = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withMountedVolume");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        var __id_volume = try volume.id();
        defer __id_volume.deinit(self.allocator);
        s = try s.arg(self.arena, "volume", .{ .eager = try qb.serializeValue(self.arena, __id_volume) });
        if (options.readOnly) |__v| s = try s.arg(self.arena, "readOnly", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return a new container snapshot, with a file added to its filesystem with text content
    pub fn withNewFile(self: Container, path: []const u8, contents: []const u8, options: struct {
        /// Permissions of the new file. Example: 0600
        permissions: ?i64 = null,
        /// A user:group to set for the file.
        /// 
        /// The user and group can either be an ID (1000:1000) or a name (foo:bar).
        /// 
        /// If the group is omitted, it defaults to the same as the user.
        owner: ?[]const u8 = null,
        /// Replace "${VAR}" or "$VAR" in the value of path according to the current environment variables defined in the container (e.g. "/$VAR/foo.txt").
        expand: ?bool = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withNewFile");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        s = try s.arg(self.arena, "contents", .{ .eager = try qb.serializeValue(self.arena, contents) });
        if (options.permissions) |__v| s = try s.arg(self.arena, "permissions", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.owner) |__v| s = try s.arg(self.arena, "owner", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Attach credentials for future publishing to a registry. Use in combination with publish
    pub fn withRegistryAuth(self: Container, address: []const u8, username: []const u8, secret: Secret) !Container {
        var s = try self.selection.select(self.arena, "withRegistryAuth");
        s = try s.arg(self.arena, "address", .{ .eager = try qb.serializeValue(self.arena, address) });
        s = try s.arg(self.arena, "username", .{ .eager = try qb.serializeValue(self.arena, username) });
        var __id_secret = try secret.id();
        defer __id_secret.deinit(self.allocator);
        s = try s.arg(self.arena, "secret", .{ .eager = try qb.serializeValue(self.arena, __id_secret) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Change the container's root filesystem. The previous root filesystem will be lost.
    pub fn withRootfs(self: Container, directory_arg: Directory) !Container {
        var s = try self.selection.select(self.arena, "withRootfs");
        var __id_directory_arg = try directory_arg.id();
        defer __id_directory_arg.deinit(self.allocator);
        s = try s.arg(self.arena, "directory", .{ .eager = try qb.serializeValue(self.arena, __id_directory_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Set a new environment variable, using a secret value
    pub fn withSecretVariable(self: Container, name: []const u8, secret: Secret) !Container {
        var s = try self.selection.select(self.arena, "withSecretVariable");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_secret = try secret.id();
        defer __id_secret.deinit(self.allocator);
        s = try s.arg(self.arena, "secret", .{ .eager = try qb.serializeValue(self.arena, __id_secret) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Establish a runtime dependency from a container to a network service.
    /// 
    /// The service will be started automatically when needed and detached when it is no longer needed, executing the default command if none is set.
    /// 
    /// The service will be reachable from the container via the provided hostname alias.
    /// 
    /// The service dependency will also convey to any files or directories produced by the container.
    pub fn withServiceBinding(self: Container, alias: []const u8, service: Service) !Container {
        var s = try self.selection.select(self.arena, "withServiceBinding");
        s = try s.arg(self.arena, "alias", .{ .eager = try qb.serializeValue(self.arena, alias) });
        var __id_service = try service.id();
        defer __id_service.deinit(self.allocator);
        s = try s.arg(self.arena, "service", .{ .eager = try qb.serializeValue(self.arena, __id_service) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return a snapshot with a symlink
    pub fn withSymlink(self: Container, target: []const u8, linkName: []const u8, options: struct {
        /// Replace "${VAR}" or "$VAR" in the value of path according to the current environment variables defined in the container (e.g. "/$VAR/foo.txt").
        expand: ?bool = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withSymlink");
        s = try s.arg(self.arena, "target", .{ .eager = try qb.serializeValue(self.arena, target) });
        s = try s.arg(self.arena, "linkName", .{ .eager = try qb.serializeValue(self.arena, linkName) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this container plus a socket forwarded to the given Unix socket path.
    pub fn withUnixSocket(self: Container, path: []const u8, source: Socket, options: struct {
        /// A user:group to set for the mounted socket.
        /// 
        /// The user and group can either be an ID (1000:1000) or a name (foo:bar).
        /// 
        /// If the group is omitted, it defaults to the same as the user.
        owner: ?[]const u8 = null,
        /// Replace "${VAR}" or "$VAR" in the value of path according to the current environment variables defined in the container (e.g. "/$VAR/foo").
        expand: ?bool = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withUnixSocket");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        var __id_source = try source.id();
        defer __id_source.deinit(self.allocator);
        s = try s.arg(self.arena, "source", .{ .eager = try qb.serializeValue(self.arena, __id_source) });
        if (options.owner) |__v| s = try s.arg(self.arena, "owner", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this container with a different command user.
    pub fn withUser(self: Container, name: []const u8) !Container {
        var s = try self.selection.select(self.arena, "withUser");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Set a new non-secret environment variable for future execs without invalidating exec cache when only its value changes.
    /// 
    /// This is an expert-only escape hatch. If a volatile value affects observable exec results, stale cached results may be reused.
    pub fn withVolatileVariable(self: Container, name: []const u8, value: []const u8) !Container {
        var s = try self.selection.select(self.arena, "withVolatileVariable");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, value) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Change the container's working directory. Like WORKDIR in Dockerfile.
    pub fn withWorkdir(self: Container, path: []const u8, options: struct {
        /// Replace "${VAR}" or "$VAR" in the value of path according to the current environment variables defined in the container (e.g. "/$VAR/foo").
        expand: ?bool = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withWorkdir");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this container minus the given OCI annotation.
    pub fn withoutAnnotation(self: Container, name: []const u8) !Container {
        var s = try self.selection.select(self.arena, "withoutAnnotation");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Remove the container's default arguments.
    pub fn withoutDefaultArgs(self: Container) !Container {
        const s = try self.selection.select(self.arena, "withoutDefaultArgs");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return a new container snapshot, with a directory removed from its filesystem
    pub fn withoutDirectory(self: Container, path: []const u8, options: struct {
        /// Replace "${VAR}" or "$VAR" in the value of path according to the current environment variables defined in the container (e.g. "/$VAR/foo").
        expand: ?bool = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withoutDirectory");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this container without a configured docker healtcheck command.
    pub fn withoutDockerHealthcheck(self: Container) !Container {
        const s = try self.selection.select(self.arena, "withoutDockerHealthcheck");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Reset the container's OCI entrypoint.
    pub fn withoutEntrypoint(self: Container, options: struct {
        /// Don't remove the default arguments when unsetting the entrypoint.
        keepDefaultArgs: ?bool = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withoutEntrypoint");
        if (options.keepDefaultArgs) |__v| s = try s.arg(self.arena, "keepDefaultArgs", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this container minus the given environment variable.
    pub fn withoutEnvVariable(self: Container, name: []const u8) !Container {
        var s = try self.selection.select(self.arena, "withoutEnvVariable");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Unexpose a previously exposed port.
    pub fn withoutExposedPort(self: Container, port: i64, options: struct {
        /// Port protocol to unexpose
        protocol: ?NetworkProtocol = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withoutExposedPort");
        s = try s.arg(self.arena, "port", .{ .eager = try qb.serializeValue(self.arena, port) });
        if (options.protocol) |__v| s = try s.arg(self.arena, "protocol", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this container with the file at the given path removed.
    pub fn withoutFile(self: Container, path: []const u8, options: struct {
        /// Replace "${VAR}" or "$VAR" in the value of path according to the current environment variables defined in the container (e.g. "/$VAR/foo.txt").
        expand: ?bool = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withoutFile");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return a new container spanshot with specified files removed
    pub fn withoutFiles(self: Container, paths: []const []const u8, options: struct {
        /// Replace "${VAR}" or "$VAR" in the value of paths according to the current environment variables defined in the container (e.g. "/$VAR/foo.txt").
        expand: ?bool = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withoutFiles");
        s = try s.arg(self.arena, "paths", .{ .eager = try qb.serializeValue(self.arena, paths) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this container minus the given environment label.
    pub fn withoutLabel(self: Container, name: []const u8) !Container {
        var s = try self.selection.select(self.arena, "withoutLabel");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this container after unmounting everything at the given path.
    pub fn withoutMount(self: Container, path: []const u8, options: struct {
        /// Replace "${VAR}" or "$VAR" in the value of path according to the current environment variables defined in the container (e.g. "/$VAR/foo").
        expand: ?bool = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withoutMount");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this container without the registry authentication of a given address.
    pub fn withoutRegistryAuth(self: Container, address: []const u8) !Container {
        var s = try self.selection.select(self.arena, "withoutRegistryAuth");
        s = try s.arg(self.arena, "address", .{ .eager = try qb.serializeValue(self.arena, address) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this container minus the given environment variable containing the secret.
    pub fn withoutSecretVariable(self: Container, name: []const u8) !Container {
        var s = try self.selection.select(self.arena, "withoutSecretVariable");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this container with a previously added Unix socket removed.
    pub fn withoutUnixSocket(self: Container, path: []const u8, options: struct {
        /// Replace "${VAR}" or "$VAR" in the value of path according to the current environment variables defined in the container (e.g. "/$VAR/foo").
        expand: ?bool = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "withoutUnixSocket");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this container with an unset command user.
    /// 
    /// Should default to root.
    pub fn withoutUser(self: Container) !Container {
        const s = try self.selection.select(self.arena, "withoutUser");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this container minus the given volatile environment variable.
    pub fn withoutVolatileVariable(self: Container, name: []const u8) !Container {
        var s = try self.selection.select(self.arena, "withoutVolatileVariable");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Unset the container's working directory.
    /// 
    /// Should default to "/".
    pub fn withoutWorkdir(self: Container) !Container {
        const s = try self.selection.select(self.arena, "withoutWorkdir");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves the working directory for all commands.
    pub fn workdir(self: Container) ![]u8 {
        const s = try self.selection.select(self.arena, "workdir");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

};

/// Reflective module API provided to functions at runtime.
pub const CurrentModule = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// The dependencies of the module.
    pub fn dependencies(self: CurrentModule) ![]const Module {
        const s = try self.selection.select(self.arena, "dependencies");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(Module, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(Module, self, "Module", __id);
        return __out;
    }

    /// The generated files and directories made on top of the module source's context directory.
    pub fn generatedContextDirectory(self: CurrentModule) !Directory {
        const s = try self.selection.select(self.arena, "generatedContextDirectory");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return all generators defined by the module
    pub fn generators(self: CurrentModule, options: struct {
        /// Only include generators matching the specified patterns
        include: ?[]const []const u8 = null,
    }) !GeneratorGroup {
        var s = try self.selection.select(self.arena, "generators");
        if (options.include) |__v| s = try s.arg(self.arena, "include", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// A unique identifier for this CurrentModule.
    pub fn id(self: CurrentModule) !CurrentModuleID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The name of the module being executed in
    pub fn name(self: CurrentModule) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The directory containing the module's source code loaded into the engine (plus any generated code that may have been created).
    pub fn source(self: CurrentModule) !Directory {
        const s = try self.selection.select(self.arena, "source");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Load a directory from the module's scratch working directory, including any changes that may have been made to it during module function execution.
    pub fn workdir(self: CurrentModule, path: []const u8, options: struct {
        /// Exclude artifacts that match the given pattern (e.g., ["node_modules/", ".git*"]).
        exclude: ?[]const []const u8 = null,
        /// Include only artifacts that match the given pattern (e.g., ["app/", "package.*"]).
        include: ?[]const []const u8 = null,
        /// Apply .gitignore filter rules inside the directory
        gitignore: ?bool = null,
    }) !Directory {
        var s = try self.selection.select(self.arena, "workdir");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        if (options.exclude) |__v| s = try s.arg(self.arena, "exclude", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.include) |__v| s = try s.arg(self.arena, "include", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.gitignore) |__v| s = try s.arg(self.arena, "gitignore", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Load a file from the module's scratch working directory, including any changes that may have been made to it during module function execution.Load a file from the module's scratch working directory, including any changes that may have been made to it during module function execution.
    pub fn workdirFile(self: CurrentModule, path: []const u8) !File {
        var s = try self.selection.select(self.arena, "workdirFile");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

pub const DiffStat = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// Number of added lines for this path.
    pub fn addedLines(self: DiffStat) !i64 {
        const s = try self.selection.select(self.arena, "addedLines");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

    /// A unique identifier for this DiffStat.
    pub fn id(self: DiffStat) !DiffStatID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// Type of change.
    pub fn kind(self: DiffStat) !DiffStatKind {
        const s = try self.selection.select(self.arena, "kind");
        const __s = try executeLeaf([]const u8, self.allocator, s, self.gql);
        defer self.allocator.free(__s);
        return try DiffStatKind.fromString(__s);
    }

    /// Previous path of the file, set only for renames.
    pub fn oldPath(self: DiffStat) !?[]u8 {
        const s = try self.selection.select(self.arena, "oldPath");
        return try executeLeaf(?[]u8, self.allocator, s, self.gql);
    }

    /// Path of the changed file or directory.
    pub fn path(self: DiffStat) ![]u8 {
        const s = try self.selection.select(self.arena, "path");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Number of removed lines for this path.
    pub fn removedLines(self: DiffStat) !i64 {
        const s = try self.selection.select(self.arena, "removedLines");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

};

/// A directory.
pub const Directory = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// Converts this directory to a local git repository
    pub fn asGit(self: Directory) !GitRepository {
        const s = try self.selection.select(self.arena, "asGit");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Load the directory as a Dagger module source
    pub fn asModule(self: Directory, options: struct {
        /// An optional subpath of the directory which contains the module's configuration file.
        /// 
        /// If not set, the module source code is loaded from the root of the directory.
        sourceRootPath: ?[]const u8 = null,
    }) !Module {
        var s = try self.selection.select(self.arena, "asModule");
        if (options.sourceRootPath) |__v| s = try s.arg(self.arena, "sourceRootPath", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Load the directory as a Dagger module source
    pub fn asModuleSource(self: Directory, options: struct {
        /// An optional subpath of the directory which contains the module's configuration file.
        /// 
        /// If not set, the module source code is loaded from the root of the directory.
        sourceRootPath: ?[]const u8 = null,
    }) !ModuleSource {
        var s = try self.selection.select(self.arena, "asModuleSource");
        if (options.sourceRootPath) |__v| s = try s.arg(self.arena, "sourceRootPath", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return the difference between this directory and another directory, typically an older snapshot.
    /// 
    /// The difference is encoded as a changeset, which also tracks removed files, and can be applied to other directories.
    pub fn changes(self: Directory, from: Directory) !Changeset {
        var s = try self.selection.select(self.arena, "changes");
        var __id_from = try from.id();
        defer __id_from.deinit(self.allocator);
        s = try s.arg(self.arena, "from", .{ .eager = try qb.serializeValue(self.arena, __id_from) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Change the owner of the directory contents recursively.
    pub fn chown(self: Directory, path: []const u8, owner: []const u8) !Directory {
        var s = try self.selection.select(self.arena, "chown");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        s = try s.arg(self.arena, "owner", .{ .eager = try qb.serializeValue(self.arena, owner) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return the difference between this directory and an another directory. The difference is encoded as a directory.
    pub fn diff(self: Directory, other: Directory) !Directory {
        var s = try self.selection.select(self.arena, "diff");
        var __id_other = try other.id();
        defer __id_other.deinit(self.allocator);
        s = try s.arg(self.arena, "other", .{ .eager = try qb.serializeValue(self.arena, __id_other) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return the directory's digest. The format of the digest is not guaranteed to be stable between releases of Dagger. It is guaranteed to be stable between invocations of the same Dagger engine.
    pub fn digest(self: Directory) ![]u8 {
        const s = try self.selection.select(self.arena, "digest");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Retrieves a directory at the given path.
    pub fn directory(self: Directory, path: []const u8) !Directory {
        var s = try self.selection.select(self.arena, "directory");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Use Dockerfile compatibility to build a container from this directory. Only use this function for Dockerfile compatibility. Otherwise use the native Container type directly, it is feature-complete and supports all Dockerfile features.
    pub fn dockerBuild(self: Directory, options: struct {
        /// Path to the Dockerfile to use (e.g., "frontend.Dockerfile").
        dockerfile: ?[]const u8 = null,
        /// The platform to build.
        platform: ?Platform = null,
        /// Build arguments to use in the build.
        buildArgs: ?[]const BuildArg = null,
        /// Target build stage to build.
        target: ?[]const u8 = null,
        /// Secrets to pass to the build.
        /// 
        /// They will be mounted at /run/secrets/[secret-name].
        secrets: ?[]const Secret = null,
        /// If set, skip the automatic init process injected into containers created by RUN statements.
        /// 
        /// This should only be used if the user requires that their exec processes be the pid 1 process in the container. Otherwise it may result in unexpected behavior.
        noInit: ?bool = null,
        /// A socket to use for SSH authentication during the build
        /// 
        /// (e.g., for Dockerfile RUN --mount=type=ssh instructions).
        /// 
        /// Typically obtained via host.unixSocket() pointing to the SSH_AUTH_SOCK.
        ssh: ?Socket = null,
    }) !Container {
        var s = try self.selection.select(self.arena, "dockerBuild");
        if (options.dockerfile) |__v| s = try s.arg(self.arena, "dockerfile", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.platform) |__v| s = try s.arg(self.arena, "platform", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.buildArgs) |__v| s = try s.arg(self.arena, "buildArgs", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.target) |__v| s = try s.arg(self.arena, "target", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.secrets) |__arg| {
            const __ids = try self.arena.alloc([]const u8, __arg.len);
            for (__arg, 0..) |__o, __i| {
                var __id = try __o.id();
                defer __id.deinit(self.allocator);
                __ids[__i] = try self.arena.dupe(u8, __id.value);
            }
            s = try s.arg(self.arena, "secrets", .{ .eager = try qb.serializeValue(self.arena, __ids) });
        }
        if (options.noInit) |__v| s = try s.arg(self.arena, "noInit", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.ssh) |__v| {
            var __id = try __v.id();
            defer __id.deinit(self.allocator);
            s = try s.arg(self.arena, "ssh", .{ .eager = try qb.serializeValue(self.arena, __id) });
        }
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Returns a list of files and directories at the given path.
    pub fn entries(self: Directory, options: struct {
        /// Location of the directory to look at (e.g., "/src").
        path: ?[]const u8 = null,
    }) ![]const []u8 {
        var s = try self.selection.select(self.arena, "entries");
        if (options.path) |__v| s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return try executeLeaf([]const []u8, self.allocator, s, self.gql);
    }

    /// check if a file or directory exists
    pub fn exists(self: Directory, path: []const u8, options: struct {
        /// If specified, also validate the type of file (e.g. "REGULAR_TYPE", "DIRECTORY_TYPE", or "SYMLINK_TYPE").
        expectedType: ?ExistsType = null,
        /// If specified, do not follow symlinks.
        doNotFollowSymlinks: ?bool = null,
    }) !bool {
        var s = try self.selection.select(self.arena, "exists");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        if (options.expectedType) |__v| s = try s.arg(self.arena, "expectedType", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.doNotFollowSymlinks) |__v| s = try s.arg(self.arena, "doNotFollowSymlinks", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return try executeLeaf(bool, self.allocator, s, self.gql);
    }

    /// Writes the contents of the directory to a path on the host.
    pub fn @"export"(self: Directory, path: []const u8, options: struct {
        /// If true, then the host directory will be wiped clean before exporting so that it exactly matches the directory being exported; this means it will delete any files on the host that aren't in the exported dir. If false (the default), the contents of the directory will be merged with any existing contents of the host directory, leaving any existing files on the host that aren't in the exported directory alone.
        wipe: ?bool = null,
    }) ![]u8 {
        var s = try self.selection.select(self.arena, "export");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        if (options.wipe) |__v| s = try s.arg(self.arena, "wipe", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Retrieve a file at the given path.
    pub fn file(self: Directory, path: []const u8) !File {
        var s = try self.selection.select(self.arena, "file");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return a snapshot with some paths included or excluded
    pub fn filter(self: Directory, options: struct {
        /// If set, paths matching one of these glob patterns is excluded from the new snapshot. Example: ["node_modules/", ".git*", ".env"]
        exclude: ?[]const []const u8 = null,
        /// If set, only paths matching one of these glob patterns is included in the new snapshot. Example: (e.g., ["app/", "package.*"]).
        include: ?[]const []const u8 = null,
        /// If set, apply .gitignore rules when filtering the directory.
        gitignore: ?bool = null,
    }) !Directory {
        var s = try self.selection.select(self.arena, "filter");
        if (options.exclude) |__v| s = try s.arg(self.arena, "exclude", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.include) |__v| s = try s.arg(self.arena, "include", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.gitignore) |__v| s = try s.arg(self.arena, "gitignore", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Search up the directory tree for a file or directory, and return its path. If no match, return null
    pub fn findUp(self: Directory, name_arg: []const u8, start: []const u8) !?[]u8 {
        var s = try self.selection.select(self.arena, "findUp");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name_arg) });
        s = try s.arg(self.arena, "start", .{ .eager = try qb.serializeValue(self.arena, start) });
        return try executeLeaf(?[]u8, self.allocator, s, self.gql);
    }

    /// Returns a list of files and directories that matche the given pattern.
    pub fn glob(self: Directory, pattern: []const u8) ![]const []u8 {
        var s = try self.selection.select(self.arena, "glob");
        s = try s.arg(self.arena, "pattern", .{ .eager = try qb.serializeValue(self.arena, pattern) });
        return try executeLeaf([]const []u8, self.allocator, s, self.gql);
    }

    /// A unique identifier for this Directory.
    pub fn id(self: Directory) !DirectoryID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// Returns the name of the directory.
    pub fn name(self: Directory) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Searches for content matching the given regular expression or literal string.
    /// 
    /// Uses Rust regex syntax; escape literal ., [, ], {, }, | with backslashes.
    pub fn search(self: Directory, pattern: []const u8, options: struct {
        /// Directory or file paths to search
        paths: ?[]const []const u8 = null,
        /// Glob patterns to match (e.g., "*.md")
        globs: ?[]const []const u8 = null,
        /// Interpret the pattern as a literal string instead of a regular expression.
        literal: ?bool = null,
        /// Enable searching across multiple lines.
        multiline: ?bool = null,
        /// Allow the . pattern to match newlines in multiline mode.
        dotall: ?bool = null,
        /// Enable case-insensitive matching.
        insensitive: ?bool = null,
        /// Honor .gitignore, .ignore, and .rgignore files.
        skipIgnored: ?bool = null,
        /// Skip hidden files (files starting with .).
        skipHidden: ?bool = null,
        /// Only return matching files, not lines and content
        filesOnly: ?bool = null,
        /// Limit the number of results to return
        limit: ?i64 = null,
    }) ![]const SearchResult {
        var s = try self.selection.select(self.arena, "search");
        s = try s.arg(self.arena, "pattern", .{ .eager = try qb.serializeValue(self.arena, pattern) });
        if (options.paths) |__v| s = try s.arg(self.arena, "paths", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.globs) |__v| s = try s.arg(self.arena, "globs", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.literal) |__v| s = try s.arg(self.arena, "literal", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.multiline) |__v| s = try s.arg(self.arena, "multiline", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.dotall) |__v| s = try s.arg(self.arena, "dotall", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.insensitive) |__v| s = try s.arg(self.arena, "insensitive", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.skipIgnored) |__v| s = try s.arg(self.arena, "skipIgnored", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.skipHidden) |__v| s = try s.arg(self.arena, "skipHidden", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.filesOnly) |__v| s = try s.arg(self.arena, "filesOnly", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.limit) |__v| s = try s.arg(self.arena, "limit", .{ .eager = try qb.serializeValue(self.arena, __v) });
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(SearchResult, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(SearchResult, self, "SearchResult", __id);
        return __out;
    }

    /// Return file status
    pub fn stat(self: Directory, path: []const u8, options: struct {
        /// If specified, do not follow symlinks.
        doNotFollowSymlinks: ?bool = null,
    }) !?Stat {
        var s = try self.selection.select(self.arena, "stat");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        if (options.doNotFollowSymlinks) |__v| s = try s.arg(self.arena, "doNotFollowSymlinks", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Force evaluation in the engine.
    pub fn sync(self: Directory) !Directory {
        const s = try self.selection.select(self.arena, "sync");
        const __id = try executeLeaf([]const u8, self.allocator, s, self.gql);
        defer self.allocator.free(__id);
        return try loadNode(Directory, self, "Directory", __id);
    }

    /// Opens an interactive terminal in new container with this directory mounted inside.
    pub fn terminal(self: Directory, options: struct {
        /// If set, override the default container used for the terminal.
        container: ?Container = null,
        /// If set, override the container's default terminal command and invoke these command arguments instead.
        cmd: ?[]const []const u8 = null,
        /// Provides Dagger access to the executed command.
        experimentalPrivilegedNesting: ?bool = null,
        /// Execute the command with all root capabilities. This is similar to running a command with "sudo" or executing "docker run" with the "--privileged" flag. Containerization does not provide any security guarantees when using this option. It should only be used when absolutely necessary and only with trusted commands.
        insecureRootCapabilities: ?bool = null,
    }) !Directory {
        var s = try self.selection.select(self.arena, "terminal");
        if (options.container) |__v| {
            var __id = try __v.id();
            defer __id.deinit(self.allocator);
            s = try s.arg(self.arena, "container", .{ .eager = try qb.serializeValue(self.arena, __id) });
        }
        if (options.cmd) |__v| s = try s.arg(self.arena, "cmd", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.experimentalPrivilegedNesting) |__v| s = try s.arg(self.arena, "experimentalPrivilegedNesting", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.insecureRootCapabilities) |__v| s = try s.arg(self.arena, "insecureRootCapabilities", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return a directory with changes from another directory applied to it.
    pub fn withChanges(self: Directory, changes_arg: Changeset) !Directory {
        var s = try self.selection.select(self.arena, "withChanges");
        var __id_changes_arg = try changes_arg.id();
        defer __id_changes_arg.deinit(self.allocator);
        s = try s.arg(self.arena, "changes", .{ .eager = try qb.serializeValue(self.arena, __id_changes_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return a snapshot with a directory added
    pub fn withDirectory(self: Directory, path: []const u8, source: Directory, options: struct {
        /// Exclude artifacts that match the given pattern (e.g., ["node_modules/", ".git*"]).
        exclude: ?[]const []const u8 = null,
        /// Include only artifacts that match the given pattern (e.g., ["app/", "package.*"]).
        include: ?[]const []const u8 = null,
        /// Apply .gitignore filter rules inside the directory
        gitignore: ?bool = null,
        /// A user:group to set for the copied directory and its contents.
        /// 
        /// The user and group can either be an ID (1000:1000) or a name (foo:bar).
        /// 
        /// If the group is omitted, it defaults to the same as the user.
        owner: ?[]const u8 = null,
        /// Permission given to the copied directory and contents (e.g., 0755).
        permissions: ?i64 = null,
    }) !Directory {
        var s = try self.selection.select(self.arena, "withDirectory");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        var __id_source = try source.id();
        defer __id_source.deinit(self.allocator);
        s = try s.arg(self.arena, "source", .{ .eager = try qb.serializeValue(self.arena, __id_source) });
        if (options.exclude) |__v| s = try s.arg(self.arena, "exclude", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.include) |__v| s = try s.arg(self.arena, "include", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.gitignore) |__v| s = try s.arg(self.arena, "gitignore", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.owner) |__v| s = try s.arg(self.arena, "owner", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.permissions) |__v| s = try s.arg(self.arena, "permissions", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Raise an error.
    pub fn withError(self: Directory, err: []const u8) !Directory {
        var s = try self.selection.select(self.arena, "withError");
        s = try s.arg(self.arena, "err", .{ .eager = try qb.serializeValue(self.arena, err) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this directory plus the contents of the given file copied to the given path.
    pub fn withFile(self: Directory, path: []const u8, source: File, options: struct {
        /// Permission given to the copied file (e.g., 0600).
        permissions: ?i64 = null,
        /// A user:group to set for the copied directory and its contents.
        /// 
        /// The user and group can either be an ID (1000:1000) or a name (foo:bar).
        /// 
        /// If the group is omitted, it defaults to the same as the user.
        owner: ?[]const u8 = null,
    }) !Directory {
        var s = try self.selection.select(self.arena, "withFile");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        var __id_source = try source.id();
        defer __id_source.deinit(self.allocator);
        s = try s.arg(self.arena, "source", .{ .eager = try qb.serializeValue(self.arena, __id_source) });
        if (options.permissions) |__v| s = try s.arg(self.arena, "permissions", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.owner) |__v| s = try s.arg(self.arena, "owner", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this directory plus the contents of the given files copied to the given path.
    pub fn withFiles(self: Directory, path: []const u8, sources: []const File, options: struct {
        /// Permission given to the copied files (e.g., 0600).
        permissions: ?i64 = null,
    }) !Directory {
        var s = try self.selection.select(self.arena, "withFiles");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        const __ids_sources = try self.arena.alloc([]const u8, sources.len);
        for (sources, 0..) |__o, __i| {
            var __id = try __o.id();
            defer __id.deinit(self.allocator);
            __ids_sources[__i] = try self.arena.dupe(u8, __id.value);
        }
        s = try s.arg(self.arena, "sources", .{ .eager = try qb.serializeValue(self.arena, __ids_sources) });
        if (options.permissions) |__v| s = try s.arg(self.arena, "permissions", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this directory plus a new directory created at the given path.
    pub fn withNewDirectory(self: Directory, path: []const u8, options: struct {
        /// Permission granted to the created directory (e.g., 0777).
        permissions: ?i64 = null,
    }) !Directory {
        var s = try self.selection.select(self.arena, "withNewDirectory");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        if (options.permissions) |__v| s = try s.arg(self.arena, "permissions", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return a snapshot with a new file added
    pub fn withNewFile(self: Directory, path: []const u8, contents: []const u8, options: struct {
        /// Permissions of the new file. Example: 0600
        permissions: ?i64 = null,
    }) !Directory {
        var s = try self.selection.select(self.arena, "withNewFile");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        s = try s.arg(self.arena, "contents", .{ .eager = try qb.serializeValue(self.arena, contents) });
        if (options.permissions) |__v| s = try s.arg(self.arena, "permissions", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this directory with the given Git-compatible patch applied.
    pub fn withPatch(self: Directory, patch: []const u8) !Directory {
        var s = try self.selection.select(self.arena, "withPatch");
        s = try s.arg(self.arena, "patch", .{ .eager = try qb.serializeValue(self.arena, patch) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this directory with the given Git-compatible patch file applied.
    pub fn withPatchFile(self: Directory, patch: File) !Directory {
        var s = try self.selection.select(self.arena, "withPatchFile");
        var __id_patch = try patch.id();
        defer __id_patch.deinit(self.allocator);
        s = try s.arg(self.arena, "patch", .{ .eager = try qb.serializeValue(self.arena, __id_patch) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return a snapshot with a symlink
    pub fn withSymlink(self: Directory, target: []const u8, linkName: []const u8) !Directory {
        var s = try self.selection.select(self.arena, "withSymlink");
        s = try s.arg(self.arena, "target", .{ .eager = try qb.serializeValue(self.arena, target) });
        s = try s.arg(self.arena, "linkName", .{ .eager = try qb.serializeValue(self.arena, linkName) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this directory with all file/dir timestamps set to the given time.
    pub fn withTimestamps(self: Directory, timestamp: i64) !Directory {
        var s = try self.selection.select(self.arena, "withTimestamps");
        s = try s.arg(self.arena, "timestamp", .{ .eager = try qb.serializeValue(self.arena, timestamp) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return a snapshot with a subdirectory removed
    pub fn withoutDirectory(self: Directory, path: []const u8) !Directory {
        var s = try self.selection.select(self.arena, "withoutDirectory");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return a snapshot with a file removed
    pub fn withoutFile(self: Directory, path: []const u8) !Directory {
        var s = try self.selection.select(self.arena, "withoutFile");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return a snapshot with files removed
    pub fn withoutFiles(self: Directory, paths: []const []const u8) !Directory {
        var s = try self.selection.select(self.arena, "withoutFiles");
        s = try s.arg(self.arena, "paths", .{ .eager = try qb.serializeValue(self.arena, paths) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

/// The Dagger engine configuration and state
pub const Engine = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// The list of connected client IDs
    pub fn clients(self: Engine) ![]const []u8 {
        const s = try self.selection.select(self.arena, "clients");
        return try executeLeaf([]const []u8, self.allocator, s, self.gql);
    }

    /// A unique identifier for this Engine.
    pub fn id(self: Engine) !EngineID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The local engine cache state tracked by dagql
    pub fn localCache(self: Engine) !EngineCache {
        const s = try self.selection.select(self.arena, "localCache");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The name of the engine instance.
    pub fn name(self: Engine) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

};

/// A cache storage for the Dagger engine
pub const EngineCache = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// The current set of entries in the cache
    pub fn entrySet(self: EngineCache, options: struct {
        key: ?[]const u8 = null,
    }) !EngineCacheEntrySet {
        var s = try self.selection.select(self.arena, "entrySet");
        if (options.key) |__v| s = try s.arg(self.arena, "key", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// A unique identifier for this EngineCache.
    pub fn id(self: EngineCache) !EngineCacheID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The maximum bytes to keep in the cache without pruning.
    pub fn maxUsedSpace(self: EngineCache) !i64 {
        const s = try self.selection.select(self.arena, "maxUsedSpace");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

    /// The target amount of free disk space the garbage collector will attempt to leave.
    pub fn minFreeSpace(self: EngineCache) !i64 {
        const s = try self.selection.select(self.arena, "minFreeSpace");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

    /// Prune the cache of releaseable entries
    pub fn prune(self: EngineCache, options: struct {
        /// Use the engine-wide default pruning policy if true, otherwise prune the whole cache of any releasable entries.
        useDefaultPolicy: ?bool = null,
        /// Override the maximum disk space to keep before pruning (e.g. "200GB" or "80%").
        maxUsedSpace_arg: ?[]const u8 = null,
        /// Override the minimum disk space to retain during pruning (e.g. "500GB" or "10%").
        reservedSpace_arg: ?[]const u8 = null,
        /// Override the minimum free disk space target during pruning (e.g. "20GB" or "20%").
        minFreeSpace_arg: ?[]const u8 = null,
        /// Override the target disk space to keep after pruning (e.g. "200GB" or "50%").
        targetSpace_arg: ?[]const u8 = null,
    }) !void {
        var s = try self.selection.select(self.arena, "prune");
        if (options.useDefaultPolicy) |__v| s = try s.arg(self.arena, "useDefaultPolicy", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.maxUsedSpace_arg) |__v| s = try s.arg(self.arena, "maxUsedSpace", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.reservedSpace_arg) |__v| s = try s.arg(self.arena, "reservedSpace", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.minFreeSpace_arg) |__v| s = try s.arg(self.arena, "minFreeSpace", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.targetSpace_arg) |__v| s = try s.arg(self.arena, "targetSpace", .{ .eager = try qb.serializeValue(self.arena, __v) });
        _ = try executeLeaf(void, self.allocator, s, self.gql);
    }

    /// The minimum amount of disk space this policy is guaranteed to retain.
    pub fn reservedSpace(self: EngineCache) !i64 {
        const s = try self.selection.select(self.arena, "reservedSpace");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

    /// The target number of bytes to keep when pruning.
    pub fn targetSpace(self: EngineCache) !i64 {
        const s = try self.selection.select(self.arena, "targetSpace");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

};

/// An individual cache entry in a cache entry set
pub const EngineCacheEntry = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// Whether the cache entry is actively being used.
    pub fn activelyUsed(self: EngineCacheEntry) !bool {
        const s = try self.selection.select(self.arena, "activelyUsed");
        return try executeLeaf(bool, self.allocator, s, self.gql);
    }

    /// The time the cache entry was created, in Unix nanoseconds.
    pub fn createdTimeUnixNano(self: EngineCacheEntry) !i64 {
        const s = try self.selection.select(self.arena, "createdTimeUnixNano");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

    /// The DagQL call that produced this cache entry.
    pub fn dagqlCall(self: EngineCacheEntry) ![]u8 {
        const s = try self.selection.select(self.arena, "dagqlCall");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The description of the cache entry.
    pub fn description(self: EngineCacheEntry) ![]u8 {
        const s = try self.selection.select(self.arena, "description");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The disk space used by the cache entry.
    pub fn diskSpaceBytes(self: EngineCacheEntry) !i64 {
        const s = try self.selection.select(self.arena, "diskSpaceBytes");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

    /// A unique identifier for this EngineCacheEntry.
    pub fn id(self: EngineCacheEntry) !EngineCacheEntryID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The most recent time the cache entry was used, in Unix nanoseconds.
    pub fn mostRecentUseTimeUnixNano(self: EngineCacheEntry) !i64 {
        const s = try self.selection.select(self.arena, "mostRecentUseTimeUnixNano");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

    /// The type of the cache record (e.g. regular, internal, frontend, source.local, source.git.checkout, exec.cachemount).
    pub fn recordType(self: EngineCacheEntry) ![]u8 {
        const s = try self.selection.select(self.arena, "recordType");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The storage record types represented by this cache entry.
    pub fn recordTypes(self: EngineCacheEntry) ![]const []u8 {
        const s = try self.selection.select(self.arena, "recordTypes");
        return try executeLeaf([]const []u8, self.allocator, s, self.gql);
    }

};

/// A set of cache entries returned by a query to a cache
pub const EngineCacheEntrySet = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// The total disk space used by the cache entries in this set.
    pub fn diskSpaceBytes(self: EngineCacheEntrySet) !i64 {
        const s = try self.selection.select(self.arena, "diskSpaceBytes");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

    /// The list of individual cache entries in the set
    pub fn entries(self: EngineCacheEntrySet) ![]const EngineCacheEntry {
        const s = try self.selection.select(self.arena, "entries");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(EngineCacheEntry, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(EngineCacheEntry, self, "EngineCacheEntry", __id);
        return __out;
    }

    /// The number of cache entries in this set.
    pub fn entryCount(self: EngineCacheEntrySet) !i64 {
        const s = try self.selection.select(self.arena, "entryCount");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

    /// A unique identifier for this EngineCacheEntrySet.
    pub fn id(self: EngineCacheEntrySet) !EngineCacheEntrySetID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

};

/// A definition of a custom enum defined in a Module.
pub const EnumTypeDef = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// A doc string for the enum, if any.
    pub fn description(self: EnumTypeDef) ![]u8 {
        const s = try self.selection.select(self.arena, "description");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// A unique identifier for this EnumTypeDef.
    pub fn id(self: EnumTypeDef) !EnumTypeDefID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The members of the enum.
    pub fn members(self: EnumTypeDef) ![]const EnumValueTypeDef {
        const s = try self.selection.select(self.arena, "members");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(EnumValueTypeDef, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(EnumValueTypeDef, self, "EnumValueTypeDef", __id);
        return __out;
    }

    /// The name of the enum.
    pub fn name(self: EnumTypeDef) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The location of this enum declaration.
    pub fn sourceMap(self: EnumTypeDef) !?SourceMap {
        const s = try self.selection.select(self.arena, "sourceMap");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// If this EnumTypeDef is associated with a Module, the name of the module. Unset otherwise.
    pub fn sourceModuleName(self: EnumTypeDef) ![]u8 {
        const s = try self.selection.select(self.arena, "sourceModuleName");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The members of the enum.
    /// @deprecated: use members instead
    pub fn values(self: EnumTypeDef) ![]const EnumValueTypeDef {
        const s = try self.selection.select(self.arena, "values");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(EnumValueTypeDef, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(EnumValueTypeDef, self, "EnumValueTypeDef", __id);
        return __out;
    }

};

/// A definition of a value in a custom enum defined in a Module.
pub const EnumValueTypeDef = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// The reason this enum member is deprecated, if any.
    pub fn deprecated(self: EnumValueTypeDef) !?[]u8 {
        const s = try self.selection.select(self.arena, "deprecated");
        return try executeLeaf(?[]u8, self.allocator, s, self.gql);
    }

    /// A doc string for the enum member, if any.
    pub fn description(self: EnumValueTypeDef) ![]u8 {
        const s = try self.selection.select(self.arena, "description");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// A unique identifier for this EnumValueTypeDef.
    pub fn id(self: EnumValueTypeDef) !EnumValueTypeDefID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The name of the enum member.
    pub fn name(self: EnumValueTypeDef) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The location of this enum member declaration.
    pub fn sourceMap(self: EnumValueTypeDef) !?SourceMap {
        const s = try self.selection.select(self.arena, "sourceMap");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The value of the enum member
    pub fn value(self: EnumValueTypeDef) ![]u8 {
        const s = try self.selection.select(self.arena, "value");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

};

pub const Env = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// Return the check with the given name from the installed modules. Must match exactly one check.
    pub fn check(self: Env, name: []const u8) !Check {
        var s = try self.selection.select(self.arena, "check");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return all checks defined by the installed modules
    pub fn checks(self: Env, options: struct {
        /// Only include checks matching the specified patterns
        include: ?[]const []const u8 = null,
        /// When true, only return annotated check functions; exclude generate-as-checks
        noGenerate: ?bool = null,
    }) !CheckGroup {
        var s = try self.selection.select(self.arena, "checks");
        if (options.include) |__v| s = try s.arg(self.arena, "include", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.noGenerate) |__v| s = try s.arg(self.arena, "noGenerate", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// A unique identifier for this Env.
    pub fn id(self: Env) !EnvID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// Retrieves an input binding by name
    pub fn input(self: Env, name: []const u8) !Binding {
        var s = try self.selection.select(self.arena, "input");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Returns all input bindings provided to the environment
    pub fn inputs(self: Env) ![]const Binding {
        const s = try self.selection.select(self.arena, "inputs");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(Binding, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(Binding, self, "Binding", __id);
        return __out;
    }

    /// Retrieves an output binding by name
    pub fn output(self: Env, name: []const u8) !Binding {
        var s = try self.selection.select(self.arena, "output");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Returns all declared output bindings for the environment
    pub fn outputs(self: Env) ![]const Binding {
        const s = try self.selection.select(self.arena, "outputs");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(Binding, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(Binding, self, "Binding", __id);
        return __out;
    }

    /// Return all services defined by the installed modules
    pub fn services(self: Env, options: struct {
        /// Only include services matching the specified patterns
        include: ?[]const []const u8 = null,
    }) !UpGroup {
        var s = try self.selection.select(self.arena, "services");
        if (options.include) |__v| s = try s.arg(self.arena, "include", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type Address in the environment
    pub fn withAddressInput(self: Env, name: []const u8, value: Address, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withAddressInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired Address output to be assigned in the environment
    pub fn withAddressOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withAddressOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type CacheVolume in the environment
    pub fn withCacheVolumeInput(self: Env, name: []const u8, value: CacheVolume, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withCacheVolumeInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired CacheVolume output to be assigned in the environment
    pub fn withCacheVolumeOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withCacheVolumeOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type Changeset in the environment
    pub fn withChangesetInput(self: Env, name: []const u8, value: Changeset, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withChangesetInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired Changeset output to be assigned in the environment
    pub fn withChangesetOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withChangesetOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type CheckGroup in the environment
    pub fn withCheckGroupInput(self: Env, name: []const u8, value: CheckGroup, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withCheckGroupInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired CheckGroup output to be assigned in the environment
    pub fn withCheckGroupOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withCheckGroupOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type Check in the environment
    pub fn withCheckInput(self: Env, name: []const u8, value: Check, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withCheckInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired Check output to be assigned in the environment
    pub fn withCheckOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withCheckOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type Cloud in the environment
    pub fn withCloudInput(self: Env, name: []const u8, value: Cloud, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withCloudInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired Cloud output to be assigned in the environment
    pub fn withCloudOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withCloudOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type Container in the environment
    pub fn withContainerInput(self: Env, name: []const u8, value: Container, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withContainerInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired Container output to be assigned in the environment
    pub fn withContainerOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withContainerOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Installs the current module into the environment, exposing its functions to the model
    /// 
    /// Contextual path arguments will be populated using the environment's workspace.
    pub fn withCurrentModule(self: Env) !Env {
        const s = try self.selection.select(self.arena, "withCurrentModule");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type DiffStat in the environment
    pub fn withDiffStatInput(self: Env, name: []const u8, value: DiffStat, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withDiffStatInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired DiffStat output to be assigned in the environment
    pub fn withDiffStatOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withDiffStatOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type Directory in the environment
    pub fn withDirectoryInput(self: Env, name: []const u8, value: Directory, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withDirectoryInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired Directory output to be assigned in the environment
    pub fn withDirectoryOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withDirectoryOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type EnvFile in the environment
    pub fn withEnvFileInput(self: Env, name: []const u8, value: EnvFile, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withEnvFileInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired EnvFile output to be assigned in the environment
    pub fn withEnvFileOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withEnvFileOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type Env in the environment
    pub fn withEnvInput(self: Env, name: []const u8, value: Env, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withEnvInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired Env output to be assigned in the environment
    pub fn withEnvOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withEnvOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type File in the environment
    pub fn withFileInput(self: Env, name: []const u8, value: File, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withFileInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired File output to be assigned in the environment
    pub fn withFileOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withFileOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type GeneratorGroup in the environment
    pub fn withGeneratorGroupInput(self: Env, name: []const u8, value: GeneratorGroup, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withGeneratorGroupInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired GeneratorGroup output to be assigned in the environment
    pub fn withGeneratorGroupOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withGeneratorGroupOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type Generator in the environment
    pub fn withGeneratorInput(self: Env, name: []const u8, value: Generator, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withGeneratorInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired Generator output to be assigned in the environment
    pub fn withGeneratorOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withGeneratorOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type GitRef in the environment
    pub fn withGitRefInput(self: Env, name: []const u8, value: GitRef, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withGitRefInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired GitRef output to be assigned in the environment
    pub fn withGitRefOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withGitRefOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type GitRepository in the environment
    pub fn withGitRepositoryInput(self: Env, name: []const u8, value: GitRepository, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withGitRepositoryInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired GitRepository output to be assigned in the environment
    pub fn withGitRepositoryOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withGitRepositoryOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type HTTPState in the environment
    pub fn withHTTPStateInput(self: Env, name: []const u8, value: HTTPState, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withHTTPStateInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired HTTPState output to be assigned in the environment
    pub fn withHTTPStateOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withHTTPStateOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type JSONValue in the environment
    pub fn withJSONValueInput(self: Env, name: []const u8, value: JSONValue, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withJSONValueInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired JSONValue output to be assigned in the environment
    pub fn withJSONValueOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withJSONValueOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Sets the main module for this environment (the project being worked on)
    /// 
    /// Contextual path arguments will be populated using the environment's workspace.
    pub fn withMainModule(self: Env, module: Module) !Env {
        var s = try self.selection.select(self.arena, "withMainModule");
        var __id_module = try module.id();
        defer __id_module.deinit(self.allocator);
        s = try s.arg(self.arena, "module", .{ .eager = try qb.serializeValue(self.arena, __id_module) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Installs a module into the environment, exposing its functions to the model
    /// 
    /// Contextual path arguments will be populated using the environment's workspace.
    /// @deprecated: Use withMainModule instead
    pub fn withModule(self: Env, module: Module) !Env {
        var s = try self.selection.select(self.arena, "withModule");
        var __id_module = try module.id();
        defer __id_module.deinit(self.allocator);
        s = try s.arg(self.arena, "module", .{ .eager = try qb.serializeValue(self.arena, __id_module) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type ModuleConfigClient in the environment
    pub fn withModuleConfigClientInput(self: Env, name: []const u8, value: ModuleConfigClient, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withModuleConfigClientInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired ModuleConfigClient output to be assigned in the environment
    pub fn withModuleConfigClientOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withModuleConfigClientOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type Module in the environment
    pub fn withModuleInput(self: Env, name: []const u8, value: Module, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withModuleInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired Module output to be assigned in the environment
    pub fn withModuleOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withModuleOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type ModuleSource in the environment
    pub fn withModuleSourceInput(self: Env, name: []const u8, value: ModuleSource, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withModuleSourceInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired ModuleSource output to be assigned in the environment
    pub fn withModuleSourceOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withModuleSourceOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type SearchResult in the environment
    pub fn withSearchResultInput(self: Env, name: []const u8, value: SearchResult, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withSearchResultInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired SearchResult output to be assigned in the environment
    pub fn withSearchResultOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withSearchResultOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type SearchSubmatch in the environment
    pub fn withSearchSubmatchInput(self: Env, name: []const u8, value: SearchSubmatch, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withSearchSubmatchInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired SearchSubmatch output to be assigned in the environment
    pub fn withSearchSubmatchOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withSearchSubmatchOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type Secret in the environment
    pub fn withSecretInput(self: Env, name: []const u8, value: Secret, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withSecretInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired Secret output to be assigned in the environment
    pub fn withSecretOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withSecretOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type Service in the environment
    pub fn withServiceInput(self: Env, name: []const u8, value: Service, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withServiceInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired Service output to be assigned in the environment
    pub fn withServiceOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withServiceOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type Socket in the environment
    pub fn withSocketInput(self: Env, name: []const u8, value: Socket, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withSocketInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired Socket output to be assigned in the environment
    pub fn withSocketOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withSocketOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type Stat in the environment
    pub fn withStatInput(self: Env, name: []const u8, value: Stat, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withStatInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired Stat output to be assigned in the environment
    pub fn withStatOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withStatOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Provides a string input binding to the environment
    pub fn withStringInput(self: Env, name: []const u8, value: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withStringInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declares a desired string output binding
    pub fn withStringOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withStringOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type UpGroup in the environment
    pub fn withUpGroupInput(self: Env, name: []const u8, value: UpGroup, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withUpGroupInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired UpGroup output to be assigned in the environment
    pub fn withUpGroupOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withUpGroupOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type Up in the environment
    pub fn withUpInput(self: Env, name: []const u8, value: Up, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withUpInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired Up output to be assigned in the environment
    pub fn withUpOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withUpOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type Volume in the environment
    pub fn withVolumeInput(self: Env, name: []const u8, value: Volume, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withVolumeInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired Volume output to be assigned in the environment
    pub fn withVolumeOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withVolumeOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Returns a new environment with the provided workspace
    pub fn withWorkspace(self: Env, workspace_arg: Directory) !Env {
        var s = try self.selection.select(self.arena, "withWorkspace");
        var __id_workspace_arg = try workspace_arg.id();
        defer __id_workspace_arg.deinit(self.allocator);
        s = try s.arg(self.arena, "workspace", .{ .eager = try qb.serializeValue(self.arena, __id_workspace_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Create or update a binding of type Workspace in the environment
    pub fn withWorkspaceInput(self: Env, name: []const u8, value: Workspace, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withWorkspaceInput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Declare a desired Workspace output to be assigned in the environment
    pub fn withWorkspaceOutput(self: Env, name: []const u8, description: []const u8) !Env {
        var s = try self.selection.select(self.arena, "withWorkspaceOutput");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Returns a new environment without any outputs
    pub fn withoutOutputs(self: Env) !Env {
        const s = try self.selection.select(self.arena, "withoutOutputs");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    pub fn workspace(self: Env) !Directory {
        const s = try self.selection.select(self.arena, "workspace");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

/// A collection of environment variables.
pub const EnvFile = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// Return as a file
    pub fn asFile(self: EnvFile) !File {
        const s = try self.selection.select(self.arena, "asFile");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Check if a variable exists
    pub fn exists(self: EnvFile, name: []const u8) !bool {
        var s = try self.selection.select(self.arena, "exists");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        return try executeLeaf(bool, self.allocator, s, self.gql);
    }

    /// Lookup a variable (last occurrence wins) and return its value, or an empty string
    pub fn get(self: EnvFile, name: []const u8, options: struct {
        /// Return the value exactly as written to the file. No quote removal or variable expansion
        raw: ?bool = null,
    }) ![]u8 {
        var s = try self.selection.select(self.arena, "get");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        if (options.raw) |__v| s = try s.arg(self.arena, "raw", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// A unique identifier for this EnvFile.
    pub fn id(self: EnvFile) !EnvFileID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// Filters variables by prefix and removes the pref from keys. Variables without the prefix are excluded. For example, with the prefix "MY_APP_" and variables: MY_APP_TOKEN=topsecret MY_APP_NAME=hello FOO=bar the resulting environment will contain: TOKEN=topsecret NAME=hello
    pub fn namespace(self: EnvFile, prefix: []const u8) !EnvFile {
        var s = try self.selection.select(self.arena, "namespace");
        s = try s.arg(self.arena, "prefix", .{ .eager = try qb.serializeValue(self.arena, prefix) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return all variables
    pub fn variables(self: EnvFile, options: struct {
        /// Return values exactly as written to the file. No quote removal or variable expansion
        raw: ?bool = null,
    }) ![]const EnvVariable {
        var s = try self.selection.select(self.arena, "variables");
        if (options.raw) |__v| s = try s.arg(self.arena, "raw", .{ .eager = try qb.serializeValue(self.arena, __v) });
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(EnvVariable, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(EnvVariable, self, "EnvVariable", __id);
        return __out;
    }

    /// Add a variable
    pub fn withVariable(self: EnvFile, name: []const u8, value: []const u8) !EnvFile {
        var s = try self.selection.select(self.arena, "withVariable");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, value) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Remove all occurrences of the named variable
    pub fn withoutVariable(self: EnvFile, name: []const u8) !EnvFile {
        var s = try self.selection.select(self.arena, "withoutVariable");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

/// An environment variable name and value.
pub const EnvVariable = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// A unique identifier for this EnvVariable.
    pub fn id(self: EnvVariable) !EnvVariableID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The environment variable name.
    pub fn name(self: EnvVariable) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The environment variable value.
    pub fn value(self: EnvVariable) ![]u8 {
        const s = try self.selection.select(self.arena, "value");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

};

pub const Error = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// A unique identifier for this Error.
    pub fn id(self: Error) !ErrorID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// A description of the error.
    pub fn message(self: Error) ![]u8 {
        const s = try self.selection.select(self.arena, "message");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The extensions of the error.
    pub fn values(self: Error) ![]const ErrorValue {
        const s = try self.selection.select(self.arena, "values");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(ErrorValue, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(ErrorValue, self, "ErrorValue", __id);
        return __out;
    }

    /// Add a value to the error.
    pub fn withValue(self: Error, name: []const u8, value: JSON) !Error {
        var s = try self.selection.select(self.arena, "withValue");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, value) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

pub const ErrorValue = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// A unique identifier for this ErrorValue.
    pub fn id(self: ErrorValue) !ErrorValueID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The name of the value.
    pub fn name(self: ErrorValue) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The value.
    pub fn value(self: ErrorValue) !JSON {
        const s = try self.selection.select(self.arena, "value");
        const __s = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = __s };
    }

};

/// An object that can be exported to the host.
/// 
/// Calling export writes the object to a path on the host filesystem and returns the path that was written.
pub const Exportable = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    pub fn @"export"(self: Exportable, path: []const u8) ![]u8 {
        var s = try self.selection.select(self.arena, "export");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    pub fn id(self: Exportable) !ExportableID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

};

/// A definition of a field on a custom object defined in a Module.
/// 
/// A field on an object has a static value, as opposed to a function on an object whose value is computed by invoking code (and can accept arguments).
pub const FieldTypeDef = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// The reason this enum member is deprecated, if any.
    pub fn deprecated(self: FieldTypeDef) !?[]u8 {
        const s = try self.selection.select(self.arena, "deprecated");
        return try executeLeaf(?[]u8, self.allocator, s, self.gql);
    }

    /// A doc string for the field, if any.
    pub fn description(self: FieldTypeDef) ![]u8 {
        const s = try self.selection.select(self.arena, "description");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// A unique identifier for this FieldTypeDef.
    pub fn id(self: FieldTypeDef) !FieldTypeDefID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The name of the field in lowerCamelCase format.
    pub fn name(self: FieldTypeDef) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The location of this field declaration.
    pub fn sourceMap(self: FieldTypeDef) !?SourceMap {
        const s = try self.selection.select(self.arena, "sourceMap");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The type of the field.
    pub fn typeDef(self: FieldTypeDef) !TypeDef {
        const s = try self.selection.select(self.arena, "typeDef");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

/// A file.
pub const File = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// Parse as an env file
    pub fn asEnvFile(self: File, options: struct {
        /// Replace "${VAR}" or "$VAR" with the value of other vars
        expand: ?bool = null,
    }) !EnvFile {
        var s = try self.selection.select(self.arena, "asEnvFile");
        if (options.expand) |__v| s = try s.arg(self.arena, "expand", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Parse the file contents as JSON.
    pub fn asJSON(self: File) !JSONValue {
        const s = try self.selection.select(self.arena, "asJSON");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Change the owner of the file recursively.
    pub fn chown(self: File, owner: []const u8) !File {
        var s = try self.selection.select(self.arena, "chown");
        s = try s.arg(self.arena, "owner", .{ .eager = try qb.serializeValue(self.arena, owner) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves the contents of the file.
    pub fn contents(self: File, options: struct {
        /// Start reading after this line
        offsetLines: ?i64 = null,
        /// Maximum number of lines to read
        limitLines: ?i64 = null,
    }) ![]u8 {
        var s = try self.selection.select(self.arena, "contents");
        if (options.offsetLines) |__v| s = try s.arg(self.arena, "offsetLines", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.limitLines) |__v| s = try s.arg(self.arena, "limitLines", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Return the file's digest. The format of the digest is not guaranteed to be stable between releases of Dagger. It is guaranteed to be stable between invocations of the same Dagger engine.
    pub fn digest(self: File, options: struct {
        /// If true, exclude metadata from the digest.
        excludeMetadata: ?bool = null,
    }) ![]u8 {
        var s = try self.selection.select(self.arena, "digest");
        if (options.excludeMetadata) |__v| s = try s.arg(self.arena, "excludeMetadata", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Writes the file to a file path on the host.
    pub fn @"export"(self: File, path: []const u8, options: struct {
        /// If allowParentDirPath is true, the path argument can be a directory path, in which case the file will be created in that directory.
        allowParentDirPath: ?bool = null,
    }) ![]u8 {
        var s = try self.selection.select(self.arena, "export");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        if (options.allowParentDirPath) |__v| s = try s.arg(self.arena, "allowParentDirPath", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// A unique identifier for this File.
    pub fn id(self: File) !FileID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// Retrieves the name of the file.
    pub fn name(self: File) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Searches for content matching the given regular expression or literal string.
    /// 
    /// Uses Rust regex syntax; escape literal ., [, ], {, }, | with backslashes.
    pub fn search(self: File, pattern: []const u8, options: struct {
        /// Interpret the pattern as a literal string instead of a regular expression.
        literal: ?bool = null,
        /// Enable searching across multiple lines.
        multiline: ?bool = null,
        /// Allow the . pattern to match newlines in multiline mode.
        dotall: ?bool = null,
        /// Enable case-insensitive matching.
        insensitive: ?bool = null,
        /// Honor .gitignore, .ignore, and .rgignore files.
        skipIgnored: ?bool = null,
        /// Skip hidden files (files starting with .).
        skipHidden: ?bool = null,
        /// Only return matching files, not lines and content
        filesOnly: ?bool = null,
        /// Limit the number of results to return
        limit: ?i64 = null,
        paths: ?[]const []const u8 = null,
        globs: ?[]const []const u8 = null,
    }) ![]const SearchResult {
        var s = try self.selection.select(self.arena, "search");
        s = try s.arg(self.arena, "pattern", .{ .eager = try qb.serializeValue(self.arena, pattern) });
        if (options.literal) |__v| s = try s.arg(self.arena, "literal", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.multiline) |__v| s = try s.arg(self.arena, "multiline", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.dotall) |__v| s = try s.arg(self.arena, "dotall", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.insensitive) |__v| s = try s.arg(self.arena, "insensitive", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.skipIgnored) |__v| s = try s.arg(self.arena, "skipIgnored", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.skipHidden) |__v| s = try s.arg(self.arena, "skipHidden", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.filesOnly) |__v| s = try s.arg(self.arena, "filesOnly", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.limit) |__v| s = try s.arg(self.arena, "limit", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.paths) |__v| s = try s.arg(self.arena, "paths", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.globs) |__v| s = try s.arg(self.arena, "globs", .{ .eager = try qb.serializeValue(self.arena, __v) });
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(SearchResult, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(SearchResult, self, "SearchResult", __id);
        return __out;
    }

    /// Retrieves the size of the file, in bytes.
    pub fn size(self: File) !i64 {
        const s = try self.selection.select(self.arena, "size");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

    /// Return file status
    pub fn stat(self: File) !?Stat {
        const s = try self.selection.select(self.arena, "stat");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Force evaluation in the engine.
    pub fn sync(self: File) !File {
        const s = try self.selection.select(self.arena, "sync");
        const __id = try executeLeaf([]const u8, self.allocator, s, self.gql);
        defer self.allocator.free(__id);
        return try loadNode(File, self, "File", __id);
    }

    /// Retrieves this file with its name set to the given name.
    pub fn withName(self: File, name_arg: []const u8) !File {
        var s = try self.selection.select(self.arena, "withName");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves the file with content replaced with the given text.
    /// 
    /// If 'all' is true, all occurrences of the pattern will be replaced.
    /// 
    /// If 'firstAfter' is specified, only the first match starting at the specified line will be replaced.
    /// 
    /// If neither are specified, and there are multiple matches for the pattern, this will error.
    /// 
    /// If there are no matches for the pattern, this will error.
    pub fn withReplaced(self: File, search_arg: []const u8, replacement: []const u8, options: struct {
        /// Replace all occurrences of the pattern.
        all: ?bool = null,
        /// Replace the first match starting from the specified line.
        firstFrom: ?i64 = null,
    }) !File {
        var s = try self.selection.select(self.arena, "withReplaced");
        s = try s.arg(self.arena, "search", .{ .eager = try qb.serializeValue(self.arena, search_arg) });
        s = try s.arg(self.arena, "replacement", .{ .eager = try qb.serializeValue(self.arena, replacement) });
        if (options.all) |__v| s = try s.arg(self.arena, "all", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.firstFrom) |__v| s = try s.arg(self.arena, "firstFrom", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves this file with its created/modified timestamps set to the given time.
    pub fn withTimestamps(self: File, timestamp: i64) !File {
        var s = try self.selection.select(self.arena, "withTimestamps");
        s = try s.arg(self.arena, "timestamp", .{ .eager = try qb.serializeValue(self.arena, timestamp) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

/// Function represents a resolver provided by a Module.
/// 
/// A function always evaluates against a parent object and is given a set of named arguments.
pub const Function = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// Arguments accepted by the function, if any.
    pub fn args(self: Function) ![]const FunctionArg {
        const s = try self.selection.select(self.arena, "args");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(FunctionArg, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(FunctionArg, self, "FunctionArg", __id);
        return __out;
    }

    /// The reason this function is deprecated, if any.
    pub fn deprecated(self: Function) !?[]u8 {
        const s = try self.selection.select(self.arena, "deprecated");
        return try executeLeaf(?[]u8, self.allocator, s, self.gql);
    }

    /// A doc string for the function, if any.
    pub fn description(self: Function) ![]u8 {
        const s = try self.selection.select(self.arena, "description");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// A unique identifier for this Function.
    pub fn id(self: Function) !FunctionID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The name of the function.
    pub fn name(self: Function) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The type returned by the function.
    pub fn returnType(self: Function) !TypeDef {
        const s = try self.selection.select(self.arena, "returnType");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The location of this function declaration.
    pub fn sourceMap(self: Function) !?SourceMap {
        const s = try self.selection.select(self.arena, "sourceMap");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// If this function is provided by a module, the name of the module. Unset otherwise.
    pub fn sourceModuleName(self: Function) ![]u8 {
        const s = try self.selection.select(self.arena, "sourceModuleName");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Returns the function with the provided argument
    pub fn withArg(self: Function, name_arg: []const u8, typeDef: TypeDef, options: struct {
        /// A doc string for the argument, if any
        description_arg: ?[]const u8 = null,
        /// A default value to use for this argument if not explicitly set by the caller, if any
        defaultValue: ?JSON = null,
        /// If the argument is a Directory or File type, default to load path from context directory, relative to root directory.
        defaultPath: ?[]const u8 = null,
        /// Patterns to ignore when loading the contextual argument value.
        ignore: ?[]const []const u8 = null,
        /// The source map for the argument definition.
        sourceMap_arg: ?SourceMap = null,
        /// If deprecated, the reason or migration path.
        deprecated_arg: ?[]const u8 = null,
        defaultAddress: ?[]const u8 = null,
    }) !Function {
        var s = try self.selection.select(self.arena, "withArg");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name_arg) });
        var __id_typeDef = try typeDef.id();
        defer __id_typeDef.deinit(self.allocator);
        s = try s.arg(self.arena, "typeDef", .{ .eager = try qb.serializeValue(self.arena, __id_typeDef) });
        if (options.description_arg) |__v| s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.defaultValue) |__v| s = try s.arg(self.arena, "defaultValue", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.defaultPath) |__v| s = try s.arg(self.arena, "defaultPath", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.ignore) |__v| s = try s.arg(self.arena, "ignore", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.sourceMap_arg) |__v| {
            var __id = try __v.id();
            defer __id.deinit(self.allocator);
            s = try s.arg(self.arena, "sourceMap", .{ .eager = try qb.serializeValue(self.arena, __id) });
        }
        if (options.deprecated_arg) |__v| s = try s.arg(self.arena, "deprecated", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.defaultAddress) |__v| s = try s.arg(self.arena, "defaultAddress", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Returns the function updated to use the provided cache policy.
    pub fn withCachePolicy(self: Function, policy: FunctionCachePolicy, options: struct {
        /// The TTL for the cache policy, if applicable. Provided as a duration string, e.g. "5m", "1h30s".
        timeToLive: ?[]const u8 = null,
    }) !Function {
        var s = try self.selection.select(self.arena, "withCachePolicy");
        s = try s.arg(self.arena, "policy", .{ .eager = try qb.serializeValue(self.arena, policy) });
        if (options.timeToLive) |__v| s = try s.arg(self.arena, "timeToLive", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Returns the function with a flag indicating it's a check.
    pub fn withCheck(self: Function) !Function {
        const s = try self.selection.select(self.arena, "withCheck");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Returns the function with the provided deprecation reason.
    pub fn withDeprecated(self: Function, options: struct {
        /// Reason or migration path describing the deprecation.
        reason: ?[]const u8 = null,
    }) !Function {
        var s = try self.selection.select(self.arena, "withDeprecated");
        if (options.reason) |__v| s = try s.arg(self.arena, "reason", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Returns the function with the given doc string.
    pub fn withDescription(self: Function, description_arg: []const u8) !Function {
        var s = try self.selection.select(self.arena, "withDescription");
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Returns the function with a flag indicating it's a generator.
    pub fn withGenerator(self: Function) !Function {
        const s = try self.selection.select(self.arena, "withGenerator");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Returns the function with the given source map.
    pub fn withSourceMap(self: Function, sourceMap_arg: SourceMap) !Function {
        var s = try self.selection.select(self.arena, "withSourceMap");
        var __id_sourceMap_arg = try sourceMap_arg.id();
        defer __id_sourceMap_arg.deinit(self.allocator);
        s = try s.arg(self.arena, "sourceMap", .{ .eager = try qb.serializeValue(self.arena, __id_sourceMap_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Returns the function with a flag indicating it returns a service for dagger up.
    pub fn withUp(self: Function) !Function {
        const s = try self.selection.select(self.arena, "withUp");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

/// An argument accepted by a function.
/// 
/// This is a specification for an argument at function definition time, not an argument passed at function call time.
pub const FunctionArg = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// Only applies to arguments of type Container. If the argument is not set, load it from the given address (e.g. alpine:latest)
    pub fn defaultAddress(self: FunctionArg) ![]u8 {
        const s = try self.selection.select(self.arena, "defaultAddress");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Only applies to arguments of type File or Directory. If the argument is not set, load it from the given path in the context directory
    pub fn defaultPath(self: FunctionArg) ![]u8 {
        const s = try self.selection.select(self.arena, "defaultPath");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// A default value to use for this argument when not explicitly set by the caller, if any.
    pub fn defaultValue(self: FunctionArg) !JSON {
        const s = try self.selection.select(self.arena, "defaultValue");
        const __s = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = __s };
    }

    /// The reason this function is deprecated, if any.
    pub fn deprecated(self: FunctionArg) !?[]u8 {
        const s = try self.selection.select(self.arena, "deprecated");
        return try executeLeaf(?[]u8, self.allocator, s, self.gql);
    }

    /// A doc string for the argument, if any.
    pub fn description(self: FunctionArg) ![]u8 {
        const s = try self.selection.select(self.arena, "description");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// A unique identifier for this FunctionArg.
    pub fn id(self: FunctionArg) !FunctionArgID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// Only applies to arguments of type Directory. The ignore patterns are applied to the input directory, and matching entries are filtered out, in a cache-efficient manner.
    pub fn ignore(self: FunctionArg) ![]const []u8 {
        const s = try self.selection.select(self.arena, "ignore");
        return try executeLeaf([]const []u8, self.allocator, s, self.gql);
    }

    /// The name of the argument in lowerCamelCase format.
    pub fn name(self: FunctionArg) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The location of this arg declaration.
    pub fn sourceMap(self: FunctionArg) !?SourceMap {
        const s = try self.selection.select(self.arena, "sourceMap");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The type of the argument.
    pub fn typeDef(self: FunctionArg) !TypeDef {
        const s = try self.selection.select(self.arena, "typeDef");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

/// An active function call.
pub const FunctionCall = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// A unique identifier for this FunctionCall.
    pub fn id(self: FunctionCall) !FunctionCallID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The argument values the function is being invoked with.
    pub fn inputArgs(self: FunctionCall) ![]const FunctionCallArgValue {
        const s = try self.selection.select(self.arena, "inputArgs");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(FunctionCallArgValue, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(FunctionCallArgValue, self, "FunctionCallArgValue", __id);
        return __out;
    }

    /// The name of the function being called.
    pub fn name(self: FunctionCall) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The value of the parent object of the function being called. If the function is top-level to the module, this is always an empty object.
    pub fn parent(self: FunctionCall) !JSON {
        const s = try self.selection.select(self.arena, "parent");
        const __s = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = __s };
    }

    /// The name of the parent object of the function being called. If the function is top-level to the module, this is the name of the module.
    pub fn parentName(self: FunctionCall) ![]u8 {
        const s = try self.selection.select(self.arena, "parentName");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Return an error from the function.
    pub fn returnError(self: FunctionCall, @"error": Error) !void {
        var s = try self.selection.select(self.arena, "returnError");
        var __id_error = try @"error".id();
        defer __id_error.deinit(self.allocator);
        s = try s.arg(self.arena, "error", .{ .eager = try qb.serializeValue(self.arena, __id_error) });
        _ = try executeLeaf(void, self.allocator, s, self.gql);
    }

    /// Set the return value of the function call to the provided value.
    pub fn returnValue(self: FunctionCall, value: JSON) !void {
        var s = try self.selection.select(self.arena, "returnValue");
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, value) });
        _ = try executeLeaf(void, self.allocator, s, self.gql);
    }

};

/// A value passed as a named argument to a function call.
pub const FunctionCallArgValue = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// A unique identifier for this FunctionCallArgValue.
    pub fn id(self: FunctionCallArgValue) !FunctionCallArgValueID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The name of the argument.
    pub fn name(self: FunctionCallArgValue) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The value of the argument represented as a JSON serialized string.
    pub fn value(self: FunctionCallArgValue) !JSON {
        const s = try self.selection.select(self.arena, "value");
        const __s = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = __s };
    }

};

/// The result of running an SDK's codegen.
pub const GeneratedCode = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// The directory containing the generated code.
    pub fn code(self: GeneratedCode) !Directory {
        const s = try self.selection.select(self.arena, "code");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// A unique identifier for this GeneratedCode.
    pub fn id(self: GeneratedCode) !GeneratedCodeID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// List of paths to mark generated in version control (i.e. .gitattributes).
    pub fn vcsGeneratedPaths(self: GeneratedCode) ![]const []u8 {
        const s = try self.selection.select(self.arena, "vcsGeneratedPaths");
        return try executeLeaf([]const []u8, self.allocator, s, self.gql);
    }

    /// List of paths to ignore in version control (i.e. .gitignore).
    pub fn vcsIgnoredPaths(self: GeneratedCode) ![]const []u8 {
        const s = try self.selection.select(self.arena, "vcsIgnoredPaths");
        return try executeLeaf([]const []u8, self.allocator, s, self.gql);
    }

    /// Set the list of paths to mark generated in version control.
    pub fn withVCSGeneratedPaths(self: GeneratedCode, paths: []const []const u8) !GeneratedCode {
        var s = try self.selection.select(self.arena, "withVCSGeneratedPaths");
        s = try s.arg(self.arena, "paths", .{ .eager = try qb.serializeValue(self.arena, paths) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Set the list of paths to ignore in version control.
    pub fn withVCSIgnoredPaths(self: GeneratedCode, paths: []const []const u8) !GeneratedCode {
        var s = try self.selection.select(self.arena, "withVCSIgnoredPaths");
        s = try s.arg(self.arena, "paths", .{ .eager = try qb.serializeValue(self.arena, paths) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

pub const Generator = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// The generated changeset from the last run
    pub fn changes(self: Generator) !Changeset {
        const s = try self.selection.select(self.arena, "changes");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Whether the generator complete
    pub fn completed(self: Generator) !bool {
        const s = try self.selection.select(self.arena, "completed");
        return try executeLeaf(bool, self.allocator, s, self.gql);
    }

    /// Return the description of the generator
    pub fn description(self: Generator) ![]u8 {
        const s = try self.selection.select(self.arena, "description");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// A unique identifier for this Generator.
    pub fn id(self: Generator) !GeneratorID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// Whether changeset from the last generator run is empty or not
    pub fn isEmpty(self: Generator) !bool {
        const s = try self.selection.select(self.arena, "isEmpty");
        return try executeLeaf(bool, self.allocator, s, self.gql);
    }

    /// Return the fully qualified name of the generator
    pub fn name(self: Generator) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The original module in which the generator has been defined
    pub fn originalModule(self: Generator) !Module {
        const s = try self.selection.select(self.arena, "originalModule");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The path of the generator within its module
    pub fn path(self: Generator) ![]const []u8 {
        const s = try self.selection.select(self.arena, "path");
        return try executeLeaf([]const []u8, self.allocator, s, self.gql);
    }

    /// Execute the generator
    pub fn run(self: Generator) !Generator {
        const s = try self.selection.select(self.arena, "run");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

pub const GeneratorGroup = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// The combined changes from the last run of the generators
    /// 
    /// If any conflict occurs, for instance if the same file is modified by multiple generators, or if a file is both modified and deleted, an error is raised and the merge of the changesets will failed.
    /// 
    /// Set 'continueOnConflicts' flag to force to merge the changes in a 'last write wins' strategy.
    pub fn changes(self: GeneratorGroup, options: struct {
        /// Strategy to apply on conflicts between generators
        onConflict: ?ChangesetsMergeConflict = null,
    }) !Changeset {
        var s = try self.selection.select(self.arena, "changes");
        if (options.onConflict) |__v| s = try s.arg(self.arena, "onConflict", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// A unique identifier for this GeneratorGroup.
    pub fn id(self: GeneratorGroup) !GeneratorGroupID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// Whether the generated changeset from the last run is empty or not
    pub fn isEmpty(self: GeneratorGroup) !bool {
        const s = try self.selection.select(self.arena, "isEmpty");
        return try executeLeaf(bool, self.allocator, s, self.gql);
    }

    /// Return a list of individual generators and their details
    pub fn list(self: GeneratorGroup) ![]const Generator {
        const s = try self.selection.select(self.arena, "list");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(Generator, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(Generator, self, "Generator", __id);
        return __out;
    }

    /// Execute all selected generators
    pub fn run(self: GeneratorGroup) !GeneratorGroup {
        const s = try self.selection.select(self.arena, "run");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

/// A git ref (tag, branch, or commit).
pub const GitRef = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// The resolved commit id at this ref.
    pub fn commit(self: GitRef) ![]u8 {
        const s = try self.selection.select(self.arena, "commit");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Find the best common ancestor between this ref and another ref.
    pub fn commonAncestor(self: GitRef, other: GitRef) !GitRef {
        var s = try self.selection.select(self.arena, "commonAncestor");
        var __id_other = try other.id();
        defer __id_other.deinit(self.allocator);
        s = try s.arg(self.arena, "other", .{ .eager = try qb.serializeValue(self.arena, __id_other) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// A unique identifier for this GitRef.
    pub fn id(self: GitRef) !GitRefID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The resolved ref name at this ref.
    pub fn ref(self: GitRef) ![]u8 {
        const s = try self.selection.select(self.arena, "ref");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The filesystem tree at this ref.
    pub fn tree(self: GitRef, options: struct {
        /// Set to true to discard .git directory.
        discardGitDir: ?bool = null,
        /// The depth of the tree to fetch.
        depth: ?i64 = null,
        /// Set to true to populate tag refs in the local checkout .git.
        includeTags: ?bool = null,
    }) !Directory {
        var s = try self.selection.select(self.arena, "tree");
        if (options.discardGitDir) |__v| s = try s.arg(self.arena, "discardGitDir", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.depth) |__v| s = try s.arg(self.arena, "depth", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.includeTags) |__v| s = try s.arg(self.arena, "includeTags", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

/// A git repository.
pub const GitRepository = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// Returns details of a branch.
    pub fn branch(self: GitRepository, name: []const u8) !GitRef {
        var s = try self.selection.select(self.arena, "branch");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// branches that match any of the given glob patterns.
    pub fn branches(self: GitRepository, options: struct {
        /// Glob patterns (e.g., "refs/tags/v*").
        patterns: ?[]const []const u8 = null,
    }) ![]const []u8 {
        var s = try self.selection.select(self.arena, "branches");
        if (options.patterns) |__v| s = try s.arg(self.arena, "patterns", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return try executeLeaf([]const []u8, self.allocator, s, self.gql);
    }

    /// Returns details of a commit.
    pub fn commit(self: GitRepository, id_arg: []const u8) !GitRef {
        var s = try self.selection.select(self.arena, "commit");
        s = try s.arg(self.arena, "id", .{ .eager = try qb.serializeValue(self.arena, id_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Returns details for HEAD.
    pub fn head(self: GitRepository) !GitRef {
        const s = try self.selection.select(self.arena, "head");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// A unique identifier for this GitRepository.
    pub fn id(self: GitRepository) !GitRepositoryID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// Returns details for the latest semver tag.
    pub fn latestVersion(self: GitRepository) !GitRef {
        const s = try self.selection.select(self.arena, "latestVersion");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Returns details of a ref.
    pub fn ref(self: GitRepository, name: []const u8) !GitRef {
        var s = try self.selection.select(self.arena, "ref");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Returns details of a tag.
    pub fn tag(self: GitRepository, name: []const u8) !GitRef {
        var s = try self.selection.select(self.arena, "tag");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// tags that match any of the given glob patterns.
    pub fn tags(self: GitRepository, options: struct {
        /// Glob patterns (e.g., "refs/tags/v*").
        patterns: ?[]const []const u8 = null,
    }) ![]const []u8 {
        var s = try self.selection.select(self.arena, "tags");
        if (options.patterns) |__v| s = try s.arg(self.arena, "patterns", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return try executeLeaf([]const []u8, self.allocator, s, self.gql);
    }

    /// Returns the changeset of uncommitted changes in the git repository.
    pub fn uncommitted(self: GitRepository) !Changeset {
        const s = try self.selection.select(self.arena, "uncommitted");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The URL of the git repository.
    pub fn url(self: GitRepository) !?[]u8 {
        const s = try self.selection.select(self.arena, "url");
        return try executeLeaf(?[]u8, self.allocator, s, self.gql);
    }

};

/// An internal persistent HTTP state.
pub const HTTPState = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// A unique identifier for this HTTPState.
    pub fn id(self: HTTPState) !HTTPStateID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

};

/// Image healthcheck configuration.
pub const HealthcheckConfig = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// Healthcheck command arguments.
    pub fn args(self: HealthcheckConfig) ![]const []u8 {
        const s = try self.selection.select(self.arena, "args");
        return try executeLeaf([]const []u8, self.allocator, s, self.gql);
    }

    /// A unique identifier for this HealthcheckConfig.
    pub fn id(self: HealthcheckConfig) !HealthcheckConfigID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// Interval between running healthcheck. Example:30s
    pub fn interval(self: HealthcheckConfig) ![]u8 {
        const s = try self.selection.select(self.arena, "interval");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The maximum number of consecutive failures before the container is marked as unhealthy. Example:3
    pub fn retries(self: HealthcheckConfig) !i64 {
        const s = try self.selection.select(self.arena, "retries");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

    /// Healthcheck command is a shell command.
    pub fn shell(self: HealthcheckConfig) !bool {
        const s = try self.selection.select(self.arena, "shell");
        return try executeLeaf(bool, self.allocator, s, self.gql);
    }

    /// StartInterval configures the duration between checks during the startup phase. Example:5s
    pub fn startInterval(self: HealthcheckConfig) ![]u8 {
        const s = try self.selection.select(self.arena, "startInterval");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// StartPeriod allows for failures during this initial startup period which do not count towards maximum number of retries. Example:0s
    pub fn startPeriod(self: HealthcheckConfig) ![]u8 {
        const s = try self.selection.select(self.arena, "startPeriod");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Healthcheck timeout. Example:3s
    pub fn timeout(self: HealthcheckConfig) ![]u8 {
        const s = try self.selection.select(self.arena, "timeout");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

};

/// Information about the host environment.
pub const Host = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// Accesses a container image on the host.
    pub fn containerImage(self: Host, name: []const u8) !Container {
        var s = try self.selection.select(self.arena, "containerImage");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Accesses a directory on the host.
    pub fn directory(self: Host, path: []const u8, options: struct {
        /// Exclude artifacts that match the given pattern (e.g., ["node_modules/", ".git*"]).
        exclude: ?[]const []const u8 = null,
        /// Include only artifacts that match the given pattern (e.g., ["app/", "package.*"]).
        include: ?[]const []const u8 = null,
        /// If true, the directory will always be reloaded from the host.
        noCache: ?bool = null,
        /// Apply .gitignore filter rules inside the directory
        gitignore: ?bool = null,
    }) !Directory {
        var s = try self.selection.select(self.arena, "directory");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        if (options.exclude) |__v| s = try s.arg(self.arena, "exclude", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.include) |__v| s = try s.arg(self.arena, "include", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.noCache) |__v| s = try s.arg(self.arena, "noCache", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.gitignore) |__v| s = try s.arg(self.arena, "gitignore", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Accesses a file on the host.
    pub fn file(self: Host, path: []const u8, options: struct {
        /// If true, the file will always be reloaded from the host.
        noCache: ?bool = null,
    }) !File {
        var s = try self.selection.select(self.arena, "file");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        if (options.noCache) |__v| s = try s.arg(self.arena, "noCache", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Search for a file or directory by walking up the tree from system workdir. Return its relative path. If no match, return null
    pub fn findUp(self: Host, name: []const u8, options: struct {
        noCache: ?bool = null,
    }) !?[]u8 {
        var s = try self.selection.select(self.arena, "findUp");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        if (options.noCache) |__v| s = try s.arg(self.arena, "noCache", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return try executeLeaf(?[]u8, self.allocator, s, self.gql);
    }

    /// A unique identifier for this Host.
    pub fn id(self: Host) !HostID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// Creates a service that forwards traffic to a specified address via the host.
    pub fn service(self: Host, ports: []const PortForward, options: struct {
        /// Upstream host to forward traffic to.
        host: ?[]const u8 = null,
    }) !Service {
        var s = try self.selection.select(self.arena, "service");
        s = try s.arg(self.arena, "ports", .{ .eager = try qb.serializeValue(self.arena, ports) });
        if (options.host) |__v| s = try s.arg(self.arena, "host", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Creates a tunnel that forwards traffic from the host to a service.
    pub fn tunnel(self: Host, service_arg: Service, options: struct {
        /// Map each service port to the same port on the host, as if the service were running natively.
        /// 
        /// Note: enabling may result in port conflicts.
        native: ?bool = null,
        /// Configure explicit port forwarding rules for the tunnel.
        /// 
        /// If a port's frontend is unspecified or 0, a random port will be chosen by the host.
        /// 
        /// If no ports are given, all of the service's ports are forwarded. If native is true, each port maps to the same port on the host. If native is false, each port maps to a random port chosen by the host.
        /// 
        /// If ports are given and native is true, the ports are additive.
        ports: ?[]const PortForward = null,
    }) !Service {
        var s = try self.selection.select(self.arena, "tunnel");
        var __id_service_arg = try service_arg.id();
        defer __id_service_arg.deinit(self.allocator);
        s = try s.arg(self.arena, "service", .{ .eager = try qb.serializeValue(self.arena, __id_service_arg) });
        if (options.native) |__v| s = try s.arg(self.arena, "native", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.ports) |__v| s = try s.arg(self.arena, "ports", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Accesses a Unix socket on the host.
    pub fn unixSocket(self: Host, path: []const u8) !Socket {
        var s = try self.selection.select(self.arena, "unixSocket");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

/// A graphql input type, which is essentially just a group of named args.
/// This is currently only used to represent pre-existing usage of graphql input types
/// in the core API. It is not used by user modules and shouldn't ever be as user
/// module accept input objects via their id rather than graphql input types.
pub const InputTypeDef = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// Static fields defined on this input object, if any.
    pub fn fields(self: InputTypeDef) ![]const FieldTypeDef {
        const s = try self.selection.select(self.arena, "fields");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(FieldTypeDef, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(FieldTypeDef, self, "FieldTypeDef", __id);
        return __out;
    }

    /// A unique identifier for this InputTypeDef.
    pub fn id(self: InputTypeDef) !InputTypeDefID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The name of the input object.
    pub fn name(self: InputTypeDef) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

};

/// A definition of a custom interface defined in a Module.
pub const InterfaceTypeDef = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// The doc string for the interface, if any.
    pub fn description(self: InterfaceTypeDef) ![]u8 {
        const s = try self.selection.select(self.arena, "description");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Functions defined on this interface, if any.
    pub fn functions(self: InterfaceTypeDef) ![]const Function {
        const s = try self.selection.select(self.arena, "functions");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(Function, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(Function, self, "Function", __id);
        return __out;
    }

    /// A unique identifier for this InterfaceTypeDef.
    pub fn id(self: InterfaceTypeDef) !InterfaceTypeDefID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The name of the interface.
    pub fn name(self: InterfaceTypeDef) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The location of this interface declaration.
    pub fn sourceMap(self: InterfaceTypeDef) !?SourceMap {
        const s = try self.selection.select(self.arena, "sourceMap");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// If this InterfaceTypeDef is associated with a Module, the name of the module. Unset otherwise.
    pub fn sourceModuleName(self: InterfaceTypeDef) ![]u8 {
        const s = try self.selection.select(self.arena, "sourceModuleName");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

};

pub const JSONValue = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// Decode an array from json
    pub fn asArray(self: JSONValue) ![]const JSONValue {
        const s = try self.selection.select(self.arena, "asArray");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(JSONValue, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(JSONValue, self, "JSONValue", __id);
        return __out;
    }

    /// Decode a boolean from json
    pub fn asBoolean(self: JSONValue) !bool {
        const s = try self.selection.select(self.arena, "asBoolean");
        return try executeLeaf(bool, self.allocator, s, self.gql);
    }

    /// Decode an integer from json
    pub fn asInteger(self: JSONValue) !i64 {
        const s = try self.selection.select(self.arena, "asInteger");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

    /// Decode a string from json
    pub fn asString(self: JSONValue) ![]u8 {
        const s = try self.selection.select(self.arena, "asString");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Return the value encoded as json
    pub fn contents(self: JSONValue, options: struct {
        /// Pretty-print
        pretty: ?bool = null,
        /// Optional line prefix
        indent: ?[]const u8 = null,
    }) !JSON {
        var s = try self.selection.select(self.arena, "contents");
        if (options.pretty) |__v| s = try s.arg(self.arena, "pretty", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.indent) |__v| s = try s.arg(self.arena, "indent", .{ .eager = try qb.serializeValue(self.arena, __v) });
        const __s = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = __s };
    }

    /// Lookup the field at the given path, and return its value.
    pub fn field(self: JSONValue, path: []const []const u8) !JSONValue {
        var s = try self.selection.select(self.arena, "field");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// List fields of the encoded object
    pub fn fields(self: JSONValue) ![]const []u8 {
        const s = try self.selection.select(self.arena, "fields");
        return try executeLeaf([]const []u8, self.allocator, s, self.gql);
    }

    /// A unique identifier for this JSONValue.
    pub fn id(self: JSONValue) !JSONValueID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// Encode a boolean to json
    pub fn newBoolean(self: JSONValue, value: bool) !JSONValue {
        var s = try self.selection.select(self.arena, "newBoolean");
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, value) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Encode an integer to json
    pub fn newInteger(self: JSONValue, value: i64) !JSONValue {
        var s = try self.selection.select(self.arena, "newInteger");
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, value) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Encode a string to json
    pub fn newString(self: JSONValue, value: []const u8) !JSONValue {
        var s = try self.selection.select(self.arena, "newString");
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, value) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return a new json value, decoded from the given content
    pub fn withContents(self: JSONValue, contents_arg: JSON) !JSONValue {
        var s = try self.selection.select(self.arena, "withContents");
        s = try s.arg(self.arena, "contents", .{ .eager = try qb.serializeValue(self.arena, contents_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Set a new field at the given path
    pub fn withField(self: JSONValue, path: []const []const u8, value: JSONValue) !JSONValue {
        var s = try self.selection.select(self.arena, "withField");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        var __id_value = try value.id();
        defer __id_value.deinit(self.allocator);
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __id_value) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

pub const LLM = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// create a branch in the LLM's history
    pub fn attempt(self: LLM, number: i64) !LLM {
        var s = try self.selection.select(self.arena, "attempt");
        s = try s.arg(self.arena, "number", .{ .eager = try qb.serializeValue(self.arena, number) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// returns the type of the current state
    pub fn bindResult(self: LLM, name: []const u8) !?Binding {
        var s = try self.selection.select(self.arena, "bindResult");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// return the LLM's current environment
    pub fn env(self: LLM) !Env {
        const s = try self.selection.select(self.arena, "env");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Indicates whether there are any queued prompts or tool results to send to the model
    pub fn hasPrompt(self: LLM) !bool {
        const s = try self.selection.select(self.arena, "hasPrompt");
        return try executeLeaf(bool, self.allocator, s, self.gql);
    }

    /// return the llm message history
    pub fn history(self: LLM) ![]const []u8 {
        const s = try self.selection.select(self.arena, "history");
        return try executeLeaf([]const []u8, self.allocator, s, self.gql);
    }

    /// return the raw llm message history as json
    pub fn historyJSON(self: LLM) !JSON {
        const s = try self.selection.select(self.arena, "historyJSON");
        const __s = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = __s };
    }

    /// A unique identifier for this LLM.
    pub fn id(self: LLM) !LLMID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// return the last llm reply from the history
    pub fn lastReply(self: LLM) ![]u8 {
        const s = try self.selection.select(self.arena, "lastReply");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Submit the queued prompt, evaluate any tool calls, queue their results, and keep going until the model ends its turn
    pub fn loop(self: LLM) !LLM {
        const s = try self.selection.select(self.arena, "loop");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// return the model used by the llm
    pub fn model(self: LLM) ![]u8 {
        const s = try self.selection.select(self.arena, "model");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// return the provider used by the llm
    pub fn provider(self: LLM) ![]u8 {
        const s = try self.selection.select(self.arena, "provider");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Submit the queued prompt or tool call results, evaluate any tool calls, and queue their results
    pub fn step(self: LLM) !LLM {
        const s = try self.selection.select(self.arena, "step");
        const __id = try executeLeaf([]const u8, self.allocator, s, self.gql);
        defer self.allocator.free(__id);
        return try loadNode(LLM, self, "LLM", __id);
    }

    /// synchronize LLM state
    pub fn sync(self: LLM) !LLM {
        const s = try self.selection.select(self.arena, "sync");
        const __id = try executeLeaf([]const u8, self.allocator, s, self.gql);
        defer self.allocator.free(__id);
        return try loadNode(LLM, self, "LLM", __id);
    }

    /// returns the token usage of the current state
    pub fn tokenUsage(self: LLM) !LLMTokenUsage {
        const s = try self.selection.select(self.arena, "tokenUsage");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// print documentation for available tools
    pub fn tools(self: LLM) ![]u8 {
        const s = try self.selection.select(self.arena, "tools");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Return a new LLM with the specified function no longer exposed as a tool
    pub fn withBlockedFunction(self: LLM, typeName: []const u8, function: []const u8) !LLM {
        var s = try self.selection.select(self.arena, "withBlockedFunction");
        s = try s.arg(self.arena, "typeName", .{ .eager = try qb.serializeValue(self.arena, typeName) });
        s = try s.arg(self.arena, "function", .{ .eager = try qb.serializeValue(self.arena, function) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// allow the LLM to interact with an environment via MCP
    pub fn withEnv(self: LLM, env_arg: Env) !LLM {
        var s = try self.selection.select(self.arena, "withEnv");
        var __id_env_arg = try env_arg.id();
        defer __id_env_arg.deinit(self.allocator);
        s = try s.arg(self.arena, "env", .{ .eager = try qb.serializeValue(self.arena, __id_env_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Add an external MCP server to the LLM
    pub fn withMCPServer(self: LLM, name: []const u8, service: Service) !LLM {
        var s = try self.selection.select(self.arena, "withMCPServer");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        var __id_service = try service.id();
        defer __id_service.deinit(self.allocator);
        s = try s.arg(self.arena, "service", .{ .eager = try qb.serializeValue(self.arena, __id_service) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// swap out the llm model
    pub fn withModel(self: LLM, model_arg: []const u8) !LLM {
        var s = try self.selection.select(self.arena, "withModel");
        s = try s.arg(self.arena, "model", .{ .eager = try qb.serializeValue(self.arena, model_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// append a prompt to the llm context
    pub fn withPrompt(self: LLM, prompt: []const u8) !LLM {
        var s = try self.selection.select(self.arena, "withPrompt");
        s = try s.arg(self.arena, "prompt", .{ .eager = try qb.serializeValue(self.arena, prompt) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// append the contents of a file to the llm context
    pub fn withPromptFile(self: LLM, file: File) !LLM {
        var s = try self.selection.select(self.arena, "withPromptFile");
        var __id_file = try file.id();
        defer __id_file.deinit(self.allocator);
        s = try s.arg(self.arena, "file", .{ .eager = try qb.serializeValue(self.arena, __id_file) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Use a static set of tools for method calls, e.g. for MCP clients that do not support dynamic tool registration
    pub fn withStaticTools(self: LLM) !LLM {
        const s = try self.selection.select(self.arena, "withStaticTools");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Add a system prompt to the LLM's environment
    pub fn withSystemPrompt(self: LLM, prompt: []const u8) !LLM {
        var s = try self.selection.select(self.arena, "withSystemPrompt");
        s = try s.arg(self.arena, "prompt", .{ .eager = try qb.serializeValue(self.arena, prompt) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Disable the default system prompt
    pub fn withoutDefaultSystemPrompt(self: LLM) !LLM {
        const s = try self.selection.select(self.arena, "withoutDefaultSystemPrompt");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Clear the message history, leaving only the system prompts
    pub fn withoutMessageHistory(self: LLM) !LLM {
        const s = try self.selection.select(self.arena, "withoutMessageHistory");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Clear the system prompts, leaving only the default system prompt
    pub fn withoutSystemPrompts(self: LLM) !LLM {
        const s = try self.selection.select(self.arena, "withoutSystemPrompts");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

pub const LLMTokenUsage = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    pub fn cachedTokenReads(self: LLMTokenUsage) !i64 {
        const s = try self.selection.select(self.arena, "cachedTokenReads");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

    pub fn cachedTokenWrites(self: LLMTokenUsage) !i64 {
        const s = try self.selection.select(self.arena, "cachedTokenWrites");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

    /// A unique identifier for this LLMTokenUsage.
    pub fn id(self: LLMTokenUsage) !LLMTokenUsageID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    pub fn inputTokens(self: LLMTokenUsage) !i64 {
        const s = try self.selection.select(self.arena, "inputTokens");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

    pub fn outputTokens(self: LLMTokenUsage) !i64 {
        const s = try self.selection.select(self.arena, "outputTokens");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

    pub fn totalTokens(self: LLMTokenUsage) !i64 {
        const s = try self.selection.select(self.arena, "totalTokens");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

};

/// A simple key value object that represents a label.
pub const Label = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// A unique identifier for this Label.
    pub fn id(self: Label) !LabelID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The label name.
    pub fn name(self: Label) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The label value.
    pub fn value(self: Label) ![]u8 {
        const s = try self.selection.select(self.arena, "value");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

};

/// A definition of a list type in a Module.
pub const ListTypeDef = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// The type of the elements in the list.
    pub fn elementTypeDef(self: ListTypeDef) !TypeDef {
        const s = try self.selection.select(self.arena, "elementTypeDef");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// A unique identifier for this ListTypeDef.
    pub fn id(self: ListTypeDef) !ListTypeDefID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

};

/// A Dagger module.
pub const Module = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// Return the check defined by the module with the given name. Must match to exactly one check.
    pub fn check(self: Module, name_arg: []const u8) !Check {
        var s = try self.selection.select(self.arena, "check");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return all checks defined by the module
    pub fn checks(self: Module, options: struct {
        /// Only include checks matching the specified patterns
        include: ?[]const []const u8 = null,
        /// When true, only return annotated check functions; exclude generate-as-checks
        noGenerate: ?bool = null,
    }) !CheckGroup {
        var s = try self.selection.select(self.arena, "checks");
        if (options.include) |__v| s = try s.arg(self.arena, "include", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.noGenerate) |__v| s = try s.arg(self.arena, "noGenerate", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The dependencies of the module.
    pub fn dependencies(self: Module) ![]const Module {
        const s = try self.selection.select(self.arena, "dependencies");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(Module, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(Module, self, "Module", __id);
        return __out;
    }

    /// The doc string of the module, if any
    pub fn description(self: Module) ![]u8 {
        const s = try self.selection.select(self.arena, "description");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Enumerations served by this module.
    pub fn enums(self: Module) ![]const TypeDef {
        const s = try self.selection.select(self.arena, "enums");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(TypeDef, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(TypeDef, self, "TypeDef", __id);
        return __out;
    }

    /// The generated files and directories made on top of the module source's context directory.
    pub fn generatedContextDirectory(self: Module) !Directory {
        const s = try self.selection.select(self.arena, "generatedContextDirectory");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return the generator defined by the module with the given name. Must match to exactly one generator.
    pub fn generator(self: Module, name_arg: []const u8) !Generator {
        var s = try self.selection.select(self.arena, "generator");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Return all generators defined by the module
    pub fn generators(self: Module, options: struct {
        /// Only include generators matching the specified patterns
        include: ?[]const []const u8 = null,
    }) !GeneratorGroup {
        var s = try self.selection.select(self.arena, "generators");
        if (options.include) |__v| s = try s.arg(self.arena, "include", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// A unique identifier for this Module.
    pub fn id(self: Module) !ModuleID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// Interfaces served by this module.
    pub fn interfaces(self: Module) ![]const TypeDef {
        const s = try self.selection.select(self.arena, "interfaces");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(TypeDef, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(TypeDef, self, "TypeDef", __id);
        return __out;
    }

    /// The introspection schema JSON file for this module.
    /// 
    /// This file represents the schema visible to the module's source code, including all core types and those from the dependencies.
    /// 
    /// Note: this is in the context of a module, so some core types may be hidden.
    pub fn introspectionSchemaJSON(self: Module) !File {
        const s = try self.selection.select(self.arena, "introspectionSchemaJSON");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The name of the module
    pub fn name(self: Module) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Objects served by this module.
    pub fn objects(self: Module) ![]const TypeDef {
        const s = try self.selection.select(self.arena, "objects");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(TypeDef, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(TypeDef, self, "TypeDef", __id);
        return __out;
    }

    /// The container that runs the module's entrypoint. It will fail to execute if the module doesn't compile.
    pub fn runtime(self: Module) !?Container {
        const s = try self.selection.select(self.arena, "runtime");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The SDK config used by this module.
    pub fn sdk(self: Module) !?SDKConfig {
        const s = try self.selection.select(self.arena, "sdk");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Serve a module's API in the current session.
    /// 
    /// Note: this can only be called once per session. In the future, it could return a stream or service to remove the side effect.
    pub fn serve(self: Module, options: struct {
        /// Expose the dependencies of this module to the client
        includeDependencies: ?bool = null,
        /// Install the module as the entrypoint, promoting its main-object methods onto the Query root
        entrypoint: ?bool = null,
    }) !void {
        var s = try self.selection.select(self.arena, "serve");
        if (options.includeDependencies) |__v| s = try s.arg(self.arena, "includeDependencies", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.entrypoint) |__v| s = try s.arg(self.arena, "entrypoint", .{ .eager = try qb.serializeValue(self.arena, __v) });
        _ = try executeLeaf(void, self.allocator, s, self.gql);
    }

    /// Return all services defined by the module
    pub fn services(self: Module, options: struct {
        /// Only include services matching the specified patterns
        include: ?[]const []const u8 = null,
    }) !UpGroup {
        var s = try self.selection.select(self.arena, "services");
        if (options.include) |__v| s = try s.arg(self.arena, "include", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The source for the module.
    pub fn source(self: Module) !?ModuleSource {
        const s = try self.selection.select(self.arena, "source");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Forces evaluation of the module, including any loading into the engine and associated validation.
    pub fn sync(self: Module) !Module {
        const s = try self.selection.select(self.arena, "sync");
        const __id = try executeLeaf([]const u8, self.allocator, s, self.gql);
        defer self.allocator.free(__id);
        return try loadNode(Module, self, "Module", __id);
    }

    /// User-defined default values, loaded from local .env files.
    pub fn userDefaults(self: Module) !EnvFile {
        const s = try self.selection.select(self.arena, "userDefaults");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Retrieves the module with the given description
    pub fn withDescription(self: Module, description_arg: []const u8) !Module {
        var s = try self.selection.select(self.arena, "withDescription");
        s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, description_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// This module plus the given Enum type and associated values
    pub fn withEnum(self: Module, @"enum": TypeDef) !Module {
        var s = try self.selection.select(self.arena, "withEnum");
        var __id_enum = try @"enum".id();
        defer __id_enum.deinit(self.allocator);
        s = try s.arg(self.arena, "enum", .{ .eager = try qb.serializeValue(self.arena, __id_enum) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// This module plus the given Interface type and associated functions
    pub fn withInterface(self: Module, iface: TypeDef) !Module {
        var s = try self.selection.select(self.arena, "withInterface");
        var __id_iface = try iface.id();
        defer __id_iface.deinit(self.allocator);
        s = try s.arg(self.arena, "iface", .{ .eager = try qb.serializeValue(self.arena, __id_iface) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// This module plus the given Object type and associated functions.
    pub fn withObject(self: Module, object: TypeDef) !Module {
        var s = try self.selection.select(self.arena, "withObject");
        var __id_object = try object.id();
        defer __id_object.deinit(self.allocator);
        s = try s.arg(self.arena, "object", .{ .eager = try qb.serializeValue(self.arena, __id_object) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

/// The client generated for the module.
pub const ModuleConfigClient = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// The directory the client is generated in.
    pub fn directory(self: ModuleConfigClient) ![]u8 {
        const s = try self.selection.select(self.arena, "directory");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The generator to use
    pub fn generator(self: ModuleConfigClient) ![]u8 {
        const s = try self.selection.select(self.arena, "generator");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// A unique identifier for this ModuleConfigClient.
    pub fn id(self: ModuleConfigClient) !ModuleConfigClientID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

};

/// The source needed to load and run a module, along with any metadata about the source such as versions/urls/etc.
pub const ModuleSource = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// Load the source as a module. If this is a local source, the parent directory must have been provided during module source creation
    pub fn asModule(self: ModuleSource) !Module {
        const s = try self.selection.select(self.arena, "asModule");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// A human readable ref string representation of this module source.
    pub fn asString(self: ModuleSource) ![]u8 {
        const s = try self.selection.select(self.arena, "asString");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The blueprint referenced by the module source.
    pub fn blueprint(self: ModuleSource) !ModuleSource {
        const s = try self.selection.select(self.arena, "blueprint");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The ref to clone the root of the git repo from. Only valid for git sources.
    pub fn cloneRef(self: ModuleSource) ![]u8 {
        const s = try self.selection.select(self.arena, "cloneRef");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The resolved commit of the git repo this source points to.
    pub fn commit(self: ModuleSource) ![]u8 {
        const s = try self.selection.select(self.arena, "commit");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The clients generated for the module.
    pub fn configClients(self: ModuleSource) ![]const ModuleConfigClient {
        const s = try self.selection.select(self.arena, "configClients");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(ModuleConfigClient, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(ModuleConfigClient, self, "ModuleConfigClient", __id);
        return __out;
    }

    /// Whether an existing dagger.json for the module was found.
    pub fn configExists(self: ModuleSource) !bool {
        const s = try self.selection.select(self.arena, "configExists");
        return try executeLeaf(bool, self.allocator, s, self.gql);
    }

    /// The full directory loaded for the module source, including the source code as a subdirectory.
    pub fn contextDirectory(self: ModuleSource) !Directory {
        const s = try self.selection.select(self.arena, "contextDirectory");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The dependencies of the module source.
    pub fn dependencies(self: ModuleSource) ![]const ModuleSource {
        const s = try self.selection.select(self.arena, "dependencies");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(ModuleSource, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(ModuleSource, self, "ModuleSource", __id);
        return __out;
    }

    /// A content-hash of the module source. Module sources with the same digest will output the same generated context and convert into the same module instance.
    pub fn digest(self: ModuleSource) ![]u8 {
        const s = try self.selection.select(self.arena, "digest");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The directory containing the module configuration and source code (source code may be in a subdir).
    pub fn directory(self: ModuleSource, path: []const u8) !Directory {
        var s = try self.selection.select(self.arena, "directory");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The engine version of the module.
    pub fn engineVersion(self: ModuleSource) ![]u8 {
        const s = try self.selection.select(self.arena, "engineVersion");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The generated files and directories made on top of the module source's context directory, returned as a Changeset.
    pub fn generatedContextChangeset(self: ModuleSource) !Changeset {
        const s = try self.selection.select(self.arena, "generatedContextChangeset");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The generated files and directories made on top of the module source's context directory.
    pub fn generatedContextDirectory(self: ModuleSource) !Directory {
        const s = try self.selection.select(self.arena, "generatedContextDirectory");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The URL to access the web view of the repository (e.g., GitHub, GitLab, Bitbucket).
    pub fn htmlRepoURL(self: ModuleSource) ![]u8 {
        const s = try self.selection.select(self.arena, "htmlRepoURL");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The URL to the source's git repo in a web browser. Only valid for git sources.
    pub fn htmlURL(self: ModuleSource) ![]u8 {
        const s = try self.selection.select(self.arena, "htmlURL");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// A unique identifier for this ModuleSource.
    pub fn id(self: ModuleSource) !ModuleSourceID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The introspection schema JSON file for this module source.
    /// 
    /// This file represents the schema visible to the module's source code, including all core types and those from the dependencies.
    /// 
    /// Note: this is in the context of a module, so some core types may be hidden.
    pub fn introspectionSchemaJSON(self: ModuleSource) !File {
        const s = try self.selection.select(self.arena, "introspectionSchemaJSON");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The kind of module source (currently local, git or dir).
    pub fn kind(self: ModuleSource) !ModuleSourceKind {
        const s = try self.selection.select(self.arena, "kind");
        const __s = try executeLeaf([]const u8, self.allocator, s, self.gql);
        defer self.allocator.free(__s);
        return try ModuleSourceKind.fromString(__s);
    }

    /// The full absolute path to the context directory on the caller's host filesystem that this module source is loaded from. Only valid for local module sources.
    pub fn localContextDirectoryPath(self: ModuleSource) ![]u8 {
        const s = try self.selection.select(self.arena, "localContextDirectoryPath");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The name of the module, including any setting via the withName API.
    pub fn moduleName(self: ModuleSource) ![]u8 {
        const s = try self.selection.select(self.arena, "moduleName");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The original name of the module as read from the module's dagger.json (or set for the first time with the withName API).
    pub fn moduleOriginalName(self: ModuleSource) ![]u8 {
        const s = try self.selection.select(self.arena, "moduleOriginalName");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The original subpath used when instantiating this module source, relative to the context directory.
    pub fn originalSubpath(self: ModuleSource) ![]u8 {
        const s = try self.selection.select(self.arena, "originalSubpath");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The pinned version of this module source.
    pub fn pin(self: ModuleSource) ![]u8 {
        const s = try self.selection.select(self.arena, "pin");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The import path corresponding to the root of the git repo this source points to. Only valid for git sources.
    pub fn repoRootPath(self: ModuleSource) ![]u8 {
        const s = try self.selection.select(self.arena, "repoRootPath");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The SDK configuration of the module.
    pub fn sdk(self: ModuleSource) !?SDKConfig {
        const s = try self.selection.select(self.arena, "sdk");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The path, relative to the context directory, that contains the module's dagger.json.
    pub fn sourceRootSubpath(self: ModuleSource) ![]u8 {
        const s = try self.selection.select(self.arena, "sourceRootSubpath");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The path to the directory containing the module's source code, relative to the context directory.
    pub fn sourceSubpath(self: ModuleSource) ![]u8 {
        const s = try self.selection.select(self.arena, "sourceSubpath");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Forces evaluation of the module source, including any loading into the engine and associated validation.
    pub fn sync(self: ModuleSource) !ModuleSource {
        const s = try self.selection.select(self.arena, "sync");
        const __id = try executeLeaf([]const u8, self.allocator, s, self.gql);
        defer self.allocator.free(__id);
        return try loadNode(ModuleSource, self, "ModuleSource", __id);
    }

    /// The toolchains referenced by the module source.
    pub fn toolchains(self: ModuleSource) ![]const ModuleSource {
        const s = try self.selection.select(self.arena, "toolchains");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(ModuleSource, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(ModuleSource, self, "ModuleSource", __id);
        return __out;
    }

    /// User-defined defaults read from local .env files
    pub fn userDefaults(self: ModuleSource) !EnvFile {
        const s = try self.selection.select(self.arena, "userDefaults");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The specified version of the git repo this source points to.
    pub fn version(self: ModuleSource) ![]u8 {
        const s = try self.selection.select(self.arena, "version");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Set a blueprint for the module source.
    pub fn withBlueprint(self: ModuleSource, blueprint_arg: ModuleSource) !ModuleSource {
        var s = try self.selection.select(self.arena, "withBlueprint");
        var __id_blueprint_arg = try blueprint_arg.id();
        defer __id_blueprint_arg.deinit(self.allocator);
        s = try s.arg(self.arena, "blueprint", .{ .eager = try qb.serializeValue(self.arena, __id_blueprint_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Update the module source with a new client to generate.
    pub fn withClient(self: ModuleSource, generator: []const u8, outputDir: []const u8) !ModuleSource {
        var s = try self.selection.select(self.arena, "withClient");
        s = try s.arg(self.arena, "generator", .{ .eager = try qb.serializeValue(self.arena, generator) });
        s = try s.arg(self.arena, "outputDir", .{ .eager = try qb.serializeValue(self.arena, outputDir) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Append the provided dependencies to the module source's dependency list.
    pub fn withDependencies(self: ModuleSource, dependencies_arg: []const ModuleSource) !ModuleSource {
        var s = try self.selection.select(self.arena, "withDependencies");
        const __ids_dependencies_arg = try self.arena.alloc([]const u8, dependencies_arg.len);
        for (dependencies_arg, 0..) |__o, __i| {
            var __id = try __o.id();
            defer __id.deinit(self.allocator);
            __ids_dependencies_arg[__i] = try self.arena.dupe(u8, __id.value);
        }
        s = try s.arg(self.arena, "dependencies", .{ .eager = try qb.serializeValue(self.arena, __ids_dependencies_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Upgrade the engine version of the module to the given value.
    pub fn withEngineVersion(self: ModuleSource, version_arg: []const u8) !ModuleSource {
        var s = try self.selection.select(self.arena, "withEngineVersion");
        s = try s.arg(self.arena, "version", .{ .eager = try qb.serializeValue(self.arena, version_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Enable the experimental features for the module source.
    pub fn withExperimentalFeatures(self: ModuleSource, features: []const ModuleSourceExperimentalFeature) !ModuleSource {
        var s = try self.selection.select(self.arena, "withExperimentalFeatures");
        s = try s.arg(self.arena, "features", .{ .eager = try qb.serializeValue(self.arena, features) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Update the module source with additional include patterns for files+directories from its context that are required for building it
    pub fn withIncludes(self: ModuleSource, patterns: []const []const u8) !ModuleSource {
        var s = try self.selection.select(self.arena, "withIncludes");
        s = try s.arg(self.arena, "patterns", .{ .eager = try qb.serializeValue(self.arena, patterns) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Update the module source with a new name.
    pub fn withName(self: ModuleSource, name: []const u8) !ModuleSource {
        var s = try self.selection.select(self.arena, "withName");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Update the module source with a new SDK.
    pub fn withSDK(self: ModuleSource, source: []const u8) !ModuleSource {
        var s = try self.selection.select(self.arena, "withSDK");
        s = try s.arg(self.arena, "source", .{ .eager = try qb.serializeValue(self.arena, source) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Update the module source with a new source subpath.
    pub fn withSourceSubpath(self: ModuleSource, path: []const u8) !ModuleSource {
        var s = try self.selection.select(self.arena, "withSourceSubpath");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Add toolchains to the module source.
    pub fn withToolchains(self: ModuleSource, toolchains_arg: []const ModuleSource) !ModuleSource {
        var s = try self.selection.select(self.arena, "withToolchains");
        const __ids_toolchains_arg = try self.arena.alloc([]const u8, toolchains_arg.len);
        for (toolchains_arg, 0..) |__o, __i| {
            var __id = try __o.id();
            defer __id.deinit(self.allocator);
            __ids_toolchains_arg[__i] = try self.arena.dupe(u8, __id.value);
        }
        s = try s.arg(self.arena, "toolchains", .{ .eager = try qb.serializeValue(self.arena, __ids_toolchains_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Update the blueprint module to the latest version.
    pub fn withUpdateBlueprint(self: ModuleSource) !ModuleSource {
        const s = try self.selection.select(self.arena, "withUpdateBlueprint");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Update one or more module dependencies.
    pub fn withUpdateDependencies(self: ModuleSource, dependencies_arg: []const []const u8) !ModuleSource {
        var s = try self.selection.select(self.arena, "withUpdateDependencies");
        s = try s.arg(self.arena, "dependencies", .{ .eager = try qb.serializeValue(self.arena, dependencies_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Update one or more toolchains.
    pub fn withUpdateToolchains(self: ModuleSource, toolchains_arg: []const []const u8) !ModuleSource {
        var s = try self.selection.select(self.arena, "withUpdateToolchains");
        s = try s.arg(self.arena, "toolchains", .{ .eager = try qb.serializeValue(self.arena, toolchains_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Update one or more clients.
    pub fn withUpdatedClients(self: ModuleSource, clients: []const []const u8) !ModuleSource {
        var s = try self.selection.select(self.arena, "withUpdatedClients");
        s = try s.arg(self.arena, "clients", .{ .eager = try qb.serializeValue(self.arena, clients) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Remove the current blueprint from the module source.
    pub fn withoutBlueprint(self: ModuleSource) !ModuleSource {
        const s = try self.selection.select(self.arena, "withoutBlueprint");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Remove a client from the module source.
    pub fn withoutClient(self: ModuleSource, path: []const u8) !ModuleSource {
        var s = try self.selection.select(self.arena, "withoutClient");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Remove the provided dependencies from the module source's dependency list.
    pub fn withoutDependencies(self: ModuleSource, dependencies_arg: []const []const u8) !ModuleSource {
        var s = try self.selection.select(self.arena, "withoutDependencies");
        s = try s.arg(self.arena, "dependencies", .{ .eager = try qb.serializeValue(self.arena, dependencies_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Disable experimental features for the module source.
    pub fn withoutExperimentalFeatures(self: ModuleSource, features: []const ModuleSourceExperimentalFeature) !ModuleSource {
        var s = try self.selection.select(self.arena, "withoutExperimentalFeatures");
        s = try s.arg(self.arena, "features", .{ .eager = try qb.serializeValue(self.arena, features) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Remove the provided toolchains from the module source.
    pub fn withoutToolchains(self: ModuleSource, toolchains_arg: []const []const u8) !ModuleSource {
        var s = try self.selection.select(self.arena, "withoutToolchains");
        s = try s.arg(self.arena, "toolchains", .{ .eager = try qb.serializeValue(self.arena, toolchains_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

/// An object with a globally unique ID.
pub const Node = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    pub fn id(self: Node) !NodeID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

};

/// A definition of a custom object defined in a Module.
pub const ObjectTypeDef = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// The function used to construct new instances of this object, if any.
    pub fn constructor(self: ObjectTypeDef) !?Function {
        const s = try self.selection.select(self.arena, "constructor");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The reason this enum member is deprecated, if any.
    pub fn deprecated(self: ObjectTypeDef) !?[]u8 {
        const s = try self.selection.select(self.arena, "deprecated");
        return try executeLeaf(?[]u8, self.allocator, s, self.gql);
    }

    /// The doc string for the object, if any.
    pub fn description(self: ObjectTypeDef) ![]u8 {
        const s = try self.selection.select(self.arena, "description");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Static fields defined on this object, if any.
    pub fn fields(self: ObjectTypeDef) ![]const FieldTypeDef {
        const s = try self.selection.select(self.arena, "fields");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(FieldTypeDef, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(FieldTypeDef, self, "FieldTypeDef", __id);
        return __out;
    }

    /// Functions defined on this object, if any.
    pub fn functions(self: ObjectTypeDef) ![]const Function {
        const s = try self.selection.select(self.arena, "functions");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(Function, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(Function, self, "Function", __id);
        return __out;
    }

    /// A unique identifier for this ObjectTypeDef.
    pub fn id(self: ObjectTypeDef) !ObjectTypeDefID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The name of the object.
    pub fn name(self: ObjectTypeDef) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The location of this object declaration.
    pub fn sourceMap(self: ObjectTypeDef) !?SourceMap {
        const s = try self.selection.select(self.arena, "sourceMap");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// If this ObjectTypeDef is associated with a Module, the name of the module. Unset otherwise.
    pub fn sourceModuleName(self: ObjectTypeDef) ![]u8 {
        const s = try self.selection.select(self.arena, "sourceModuleName");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

};

/// A port exposed by a container.
pub const Port = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// The port description.
    pub fn description(self: Port) !?[]u8 {
        const s = try self.selection.select(self.arena, "description");
        return try executeLeaf(?[]u8, self.allocator, s, self.gql);
    }

    /// Skip the health check when run as a service.
    pub fn experimentalSkipHealthcheck(self: Port) !bool {
        const s = try self.selection.select(self.arena, "experimentalSkipHealthcheck");
        return try executeLeaf(bool, self.allocator, s, self.gql);
    }

    /// A unique identifier for this Port.
    pub fn id(self: Port) !PortID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The port number.
    pub fn port(self: Port) !i64 {
        const s = try self.selection.select(self.arena, "port");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

    /// The transport layer protocol.
    pub fn protocol(self: Port) !NetworkProtocol {
        const s = try self.selection.select(self.arena, "protocol");
        const __s = try executeLeaf([]const u8, self.allocator, s, self.gql);
        defer self.allocator.free(__s);
        return try NetworkProtocol.fromString(__s);
    }

};

/// An internal persistent bare git mirror.
pub const RemoteGitMirror = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// A unique identifier for this RemoteGitMirror.
    pub fn id(self: RemoteGitMirror) !RemoteGitMirrorID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

};

/// The SDK config of the module.
pub const SDKConfig = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// Whether to start the SDK runtime in debug mode with an interactive terminal.
    pub fn debug(self: SDKConfig) !bool {
        const s = try self.selection.select(self.arena, "debug");
        return try executeLeaf(bool, self.allocator, s, self.gql);
    }

    /// A unique identifier for this SDKConfig.
    pub fn id(self: SDKConfig) !SDKConfigID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// Source of the SDK. Either a name of a builtin SDK or a module source ref string pointing to the SDK's implementation.
    pub fn source(self: SDKConfig) ![]u8 {
        const s = try self.selection.select(self.arena, "source");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

};

/// A definition of a custom scalar defined in a Module.
pub const ScalarTypeDef = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// A doc string for the scalar, if any.
    pub fn description(self: ScalarTypeDef) ![]u8 {
        const s = try self.selection.select(self.arena, "description");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// A unique identifier for this ScalarTypeDef.
    pub fn id(self: ScalarTypeDef) !ScalarTypeDefID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The name of the scalar.
    pub fn name(self: ScalarTypeDef) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// If this ScalarTypeDef is associated with a Module, the name of the module. Unset otherwise.
    pub fn sourceModuleName(self: ScalarTypeDef) ![]u8 {
        const s = try self.selection.select(self.arena, "sourceModuleName");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

};

pub const SearchResult = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// The byte offset of this line within the file.
    pub fn absoluteOffset(self: SearchResult) !i64 {
        const s = try self.selection.select(self.arena, "absoluteOffset");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

    /// The path to the file that matched.
    pub fn filePath(self: SearchResult) ![]u8 {
        const s = try self.selection.select(self.arena, "filePath");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// A unique identifier for this SearchResult.
    pub fn id(self: SearchResult) !SearchResultID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The first line that matched.
    pub fn lineNumber(self: SearchResult) !i64 {
        const s = try self.selection.select(self.arena, "lineNumber");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

    /// The line content that matched.
    pub fn matchedLines(self: SearchResult) ![]u8 {
        const s = try self.selection.select(self.arena, "matchedLines");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Sub-match positions and content within the matched lines.
    pub fn submatches(self: SearchResult) ![]const SearchSubmatch {
        const s = try self.selection.select(self.arena, "submatches");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(SearchSubmatch, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(SearchSubmatch, self, "SearchSubmatch", __id);
        return __out;
    }

};

pub const SearchSubmatch = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// The match's end offset within the matched lines.
    pub fn end(self: SearchSubmatch) !i64 {
        const s = try self.selection.select(self.arena, "end");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

    /// A unique identifier for this SearchSubmatch.
    pub fn id(self: SearchSubmatch) !SearchSubmatchID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The match's start offset within the matched lines.
    pub fn start(self: SearchSubmatch) !i64 {
        const s = try self.selection.select(self.arena, "start");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

    /// The matched text.
    pub fn text(self: SearchSubmatch) ![]u8 {
        const s = try self.selection.select(self.arena, "text");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

};

/// A reference to a secret value, which can be handled more safely than the value itself.
pub const Secret = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// A unique identifier for this Secret.
    pub fn id(self: Secret) !SecretID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The name of this secret.
    pub fn name(self: Secret) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The value of this secret.
    pub fn plaintext(self: Secret) ![]u8 {
        const s = try self.selection.select(self.arena, "plaintext");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The URI of this secret.
    pub fn uri(self: Secret) ![]u8 {
        const s = try self.selection.select(self.arena, "uri");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

};

/// A content-addressed service providing TCP connectivity.
pub const Service = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// Retrieves an endpoint that clients can use to reach this container.
    /// 
    /// If no port is specified, the first exposed port is used. If none exist an error is returned.
    /// 
    /// If a scheme is specified, a URL is returned. Otherwise, a host:port pair is returned.
    pub fn endpoint(self: Service, options: struct {
        /// The exposed port number for the endpoint
        port: ?i64 = null,
        /// Return a URL with the given scheme, eg. http for http://
        scheme: ?[]const u8 = null,
    }) ![]u8 {
        var s = try self.selection.select(self.arena, "endpoint");
        if (options.port) |__v| s = try s.arg(self.arena, "port", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.scheme) |__v| s = try s.arg(self.arena, "scheme", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Retrieves a hostname which can be used by clients to reach this container.
    pub fn hostname(self: Service) ![]u8 {
        const s = try self.selection.select(self.arena, "hostname");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// A unique identifier for this Service.
    pub fn id(self: Service) !ServiceID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// Retrieves the list of ports provided by the service.
    pub fn ports(self: Service) ![]const Port {
        const s = try self.selection.select(self.arena, "ports");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(Port, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(Port, self, "Port", __id);
        return __out;
    }

    /// Start the service and wait for its health checks to succeed.
    /// 
    /// Services bound to a Container do not need to be manually started.
    pub fn start(self: Service) !Service {
        const s = try self.selection.select(self.arena, "start");
        const __id = try executeLeaf([]const u8, self.allocator, s, self.gql);
        defer self.allocator.free(__id);
        return try loadNode(Service, self, "Service", __id);
    }

    /// Stop the service.
    pub fn stop(self: Service, options: struct {
        /// Immediately kill the service without waiting for a graceful exit
        kill: ?bool = null,
    }) !Service {
        var s = try self.selection.select(self.arena, "stop");
        if (options.kill) |__v| s = try s.arg(self.arena, "kill", .{ .eager = try qb.serializeValue(self.arena, __v) });
        const __id = try executeLeaf([]const u8, self.allocator, s, self.gql);
        defer self.allocator.free(__id);
        return try loadNode(Service, self, "Service", __id);
    }

    /// Forces evaluation of the pipeline in the engine.
    pub fn sync(self: Service) !Service {
        const s = try self.selection.select(self.arena, "sync");
        const __id = try executeLeaf([]const u8, self.allocator, s, self.gql);
        defer self.allocator.free(__id);
        return try loadNode(Service, self, "Service", __id);
    }

    pub fn terminal(self: Service, options: struct {
        cmd: ?[]const []const u8 = null,
    }) !Service {
        var s = try self.selection.select(self.arena, "terminal");
        if (options.cmd) |__v| s = try s.arg(self.arena, "cmd", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Creates a tunnel that forwards traffic from the caller's network to this service.
    pub fn up(self: Service, options: struct {
        /// List of frontend/backend port mappings to forward.
        /// 
        /// Frontend is the port accepting traffic on the host, backend is the service port.
        ports_arg: ?[]const PortForward = null,
        /// Bind each tunnel port to a random port on the host.
        random: ?bool = null,
    }) !void {
        var s = try self.selection.select(self.arena, "up");
        if (options.ports_arg) |__v| s = try s.arg(self.arena, "ports", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.random) |__v| s = try s.arg(self.arena, "random", .{ .eager = try qb.serializeValue(self.arena, __v) });
        _ = try executeLeaf(void, self.allocator, s, self.gql);
    }

    /// Configures a hostname which can be used by clients within the session to reach this container.
    pub fn withHostname(self: Service, hostname_arg: []const u8) !Service {
        var s = try self.selection.select(self.arena, "withHostname");
        s = try s.arg(self.arena, "hostname", .{ .eager = try qb.serializeValue(self.arena, hostname_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

/// A Unix or TCP/IP socket that can be mounted into a container.
pub const Socket = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// A unique identifier for this Socket.
    pub fn id(self: Socket) !SocketID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

};

/// Source location information.
pub const SourceMap = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// The column number within the line.
    pub fn column(self: SourceMap) !i64 {
        const s = try self.selection.select(self.arena, "column");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

    /// The filename from the module source.
    pub fn filename(self: SourceMap) ![]u8 {
        const s = try self.selection.select(self.arena, "filename");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// A unique identifier for this SourceMap.
    pub fn id(self: SourceMap) !SourceMapID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The line number within the filename.
    pub fn line(self: SourceMap) !i64 {
        const s = try self.selection.select(self.arena, "line");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

    /// The module dependency this was declared in.
    pub fn module(self: SourceMap) ![]u8 {
        const s = try self.selection.select(self.arena, "module");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The URL to the file, if any. This can be used to link to the source map in the browser.
    pub fn url(self: SourceMap) ![]u8 {
        const s = try self.selection.select(self.arena, "url");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

};

/// A file or directory status object.
pub const Stat = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// file type
    pub fn fileType(self: Stat) !?FileType {
        const s = try self.selection.select(self.arena, "fileType");
        const __s = try executeLeaf(?[]const u8, self.allocator, s, self.gql);
        const __v = __s orelse return null;
        defer self.allocator.free(__v);
        return try FileType.fromString(__v);
    }

    /// A unique identifier for this Stat.
    pub fn id(self: Stat) !StatID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// file name
    pub fn name(self: Stat) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// permission bits
    pub fn permissions(self: Stat) !i64 {
        const s = try self.selection.select(self.arena, "permissions");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

    /// file size
    pub fn size(self: Stat) !i64 {
        const s = try self.selection.select(self.arena, "size");
        return try executeLeaf(i64, self.allocator, s, self.gql);
    }

};

/// An object that can be force-evaluated.
/// 
/// Calling sync ensures that the object's entire dependency DAG has been evaluated, returning the object's ID once complete.
pub const Syncer = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    pub fn id(self: Syncer) !SyncerID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    pub fn sync(self: Syncer) !Syncer {
        const s = try self.selection.select(self.arena, "sync");
        const __id = try executeLeaf([]const u8, self.allocator, s, self.gql);
        defer self.allocator.free(__id);
        return try loadNode(Syncer, self, "Syncer", __id);
    }

};

/// An interactive terminal that clients can connect to.
pub const Terminal = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// A unique identifier for this Terminal.
    pub fn id(self: Terminal) !TerminalID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// Forces evaluation of the pipeline in the engine.
    /// 
    /// It doesn't run the default command if no exec has been set.
    pub fn sync(self: Terminal) !Terminal {
        const s = try self.selection.select(self.arena, "sync");
        const __id = try executeLeaf([]const u8, self.allocator, s, self.gql);
        defer self.allocator.free(__id);
        return try loadNode(Terminal, self, "Terminal", __id);
    }

};

/// A definition of a parameter or return type in a Module.
pub const TypeDef = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// If kind is ENUM, the enum-specific type definition. If kind is not ENUM, this will be null.
    pub fn asEnum(self: TypeDef) !?EnumTypeDef {
        const s = try self.selection.select(self.arena, "asEnum");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// If kind is INPUT, the input-specific type definition. If kind is not INPUT, this will be null.
    pub fn asInput(self: TypeDef) !?InputTypeDef {
        const s = try self.selection.select(self.arena, "asInput");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// If kind is INTERFACE, the interface-specific type definition. If kind is not INTERFACE, this will be null.
    pub fn asInterface(self: TypeDef) !?InterfaceTypeDef {
        const s = try self.selection.select(self.arena, "asInterface");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// If kind is LIST, the list-specific type definition. If kind is not LIST, this will be null.
    pub fn asList(self: TypeDef) !?ListTypeDef {
        const s = try self.selection.select(self.arena, "asList");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// If kind is OBJECT, the object-specific type definition. If kind is not OBJECT, this will be null.
    pub fn asObject(self: TypeDef) !?ObjectTypeDef {
        const s = try self.selection.select(self.arena, "asObject");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// If kind is SCALAR, the scalar-specific type definition. If kind is not SCALAR, this will be null.
    pub fn asScalar(self: TypeDef) !?ScalarTypeDef {
        const s = try self.selection.select(self.arena, "asScalar");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// A unique identifier for this TypeDef.
    pub fn id(self: TypeDef) !TypeDefID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// The kind of type this is (e.g. primitive, list, object).
    pub fn kind(self: TypeDef) !TypeDefKind {
        const s = try self.selection.select(self.arena, "kind");
        const __s = try executeLeaf([]const u8, self.allocator, s, self.gql);
        defer self.allocator.free(__s);
        return try TypeDefKind.fromString(__s);
    }

    /// The canonical non-optional name of the type.
    pub fn name(self: TypeDef) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Whether this type can be set to null. Defaults to false.
    pub fn optional(self: TypeDef) !bool {
        const s = try self.selection.select(self.arena, "optional");
        return try executeLeaf(bool, self.allocator, s, self.gql);
    }

    /// Adds a function for constructing a new instance of an Object TypeDef, failing if the type is not an object.
    pub fn withConstructor(self: TypeDef, function: Function) !TypeDef {
        var s = try self.selection.select(self.arena, "withConstructor");
        var __id_function = try function.id();
        defer __id_function.deinit(self.allocator);
        s = try s.arg(self.arena, "function", .{ .eager = try qb.serializeValue(self.arena, __id_function) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Returns a TypeDef of kind Enum with the provided name.
    /// 
    /// Note that an enum's values may be omitted if the intent is only to refer to an enum. This is how functions are able to return their own, or any other circular reference.
    pub fn withEnum(self: TypeDef, name_arg: []const u8, options: struct {
        /// A doc string for the enum, if any
        description: ?[]const u8 = null,
        /// The source map for the enum definition.
        sourceMap: ?SourceMap = null,
    }) !TypeDef {
        var s = try self.selection.select(self.arena, "withEnum");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name_arg) });
        if (options.description) |__v| s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.sourceMap) |__v| {
            var __id = try __v.id();
            defer __id.deinit(self.allocator);
            s = try s.arg(self.arena, "sourceMap", .{ .eager = try qb.serializeValue(self.arena, __id) });
        }
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Adds a static value for an Enum TypeDef, failing if the type is not an enum.
    pub fn withEnumMember(self: TypeDef, name_arg: []const u8, options: struct {
        /// The value of the member in the enum
        value: ?[]const u8 = null,
        /// A doc string for the member, if any
        description: ?[]const u8 = null,
        /// The source map for the enum member definition.
        sourceMap: ?SourceMap = null,
        /// If deprecated, the reason or migration path.
        deprecated: ?[]const u8 = null,
    }) !TypeDef {
        var s = try self.selection.select(self.arena, "withEnumMember");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name_arg) });
        if (options.value) |__v| s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.description) |__v| s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.sourceMap) |__v| {
            var __id = try __v.id();
            defer __id.deinit(self.allocator);
            s = try s.arg(self.arena, "sourceMap", .{ .eager = try qb.serializeValue(self.arena, __id) });
        }
        if (options.deprecated) |__v| s = try s.arg(self.arena, "deprecated", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Adds a static value for an Enum TypeDef, failing if the type is not an enum.
    /// @deprecated: Use `withEnumMember` instead
    pub fn withEnumValue(self: TypeDef, value: []const u8, options: struct {
        /// A doc string for the value, if any
        description: ?[]const u8 = null,
        /// The source map for the enum value definition.
        sourceMap: ?SourceMap = null,
        /// If deprecated, the reason or migration path.
        deprecated: ?[]const u8 = null,
    }) !TypeDef {
        var s = try self.selection.select(self.arena, "withEnumValue");
        s = try s.arg(self.arena, "value", .{ .eager = try qb.serializeValue(self.arena, value) });
        if (options.description) |__v| s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.sourceMap) |__v| {
            var __id = try __v.id();
            defer __id.deinit(self.allocator);
            s = try s.arg(self.arena, "sourceMap", .{ .eager = try qb.serializeValue(self.arena, __id) });
        }
        if (options.deprecated) |__v| s = try s.arg(self.arena, "deprecated", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Adds a static field for an Object TypeDef, failing if the type is not an object.
    pub fn withField(self: TypeDef, name_arg: []const u8, typeDef: TypeDef, options: struct {
        /// A doc string for the field, if any
        description: ?[]const u8 = null,
        /// The source map for the field definition.
        sourceMap: ?SourceMap = null,
        /// If deprecated, the reason or migration path.
        deprecated: ?[]const u8 = null,
    }) !TypeDef {
        var s = try self.selection.select(self.arena, "withField");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name_arg) });
        var __id_typeDef = try typeDef.id();
        defer __id_typeDef.deinit(self.allocator);
        s = try s.arg(self.arena, "typeDef", .{ .eager = try qb.serializeValue(self.arena, __id_typeDef) });
        if (options.description) |__v| s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.sourceMap) |__v| {
            var __id = try __v.id();
            defer __id.deinit(self.allocator);
            s = try s.arg(self.arena, "sourceMap", .{ .eager = try qb.serializeValue(self.arena, __id) });
        }
        if (options.deprecated) |__v| s = try s.arg(self.arena, "deprecated", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Adds a function for an Object or Interface TypeDef, failing if the type is not one of those kinds.
    pub fn withFunction(self: TypeDef, function: Function) !TypeDef {
        var s = try self.selection.select(self.arena, "withFunction");
        var __id_function = try function.id();
        defer __id_function.deinit(self.allocator);
        s = try s.arg(self.arena, "function", .{ .eager = try qb.serializeValue(self.arena, __id_function) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Returns a TypeDef of kind Interface with the provided name.
    pub fn withInterface(self: TypeDef, name_arg: []const u8, options: struct {
        description: ?[]const u8 = null,
        sourceMap: ?SourceMap = null,
    }) !TypeDef {
        var s = try self.selection.select(self.arena, "withInterface");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name_arg) });
        if (options.description) |__v| s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.sourceMap) |__v| {
            var __id = try __v.id();
            defer __id.deinit(self.allocator);
            s = try s.arg(self.arena, "sourceMap", .{ .eager = try qb.serializeValue(self.arena, __id) });
        }
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Sets the kind of the type.
    pub fn withKind(self: TypeDef, kind_arg: TypeDefKind) !TypeDef {
        var s = try self.selection.select(self.arena, "withKind");
        s = try s.arg(self.arena, "kind", .{ .eager = try qb.serializeValue(self.arena, kind_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Returns a TypeDef of kind List with the provided type for its elements.
    pub fn withListOf(self: TypeDef, elementType: TypeDef) !TypeDef {
        var s = try self.selection.select(self.arena, "withListOf");
        var __id_elementType = try elementType.id();
        defer __id_elementType.deinit(self.allocator);
        s = try s.arg(self.arena, "elementType", .{ .eager = try qb.serializeValue(self.arena, __id_elementType) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Returns a TypeDef of kind Object with the provided name.
    /// 
    /// Note that an object's fields and functions may be omitted if the intent is only to refer to an object. This is how functions are able to return their own object, or any other circular reference.
    pub fn withObject(self: TypeDef, name_arg: []const u8, options: struct {
        description: ?[]const u8 = null,
        sourceMap: ?SourceMap = null,
        deprecated: ?[]const u8 = null,
    }) !TypeDef {
        var s = try self.selection.select(self.arena, "withObject");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name_arg) });
        if (options.description) |__v| s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.sourceMap) |__v| {
            var __id = try __v.id();
            defer __id.deinit(self.allocator);
            s = try s.arg(self.arena, "sourceMap", .{ .eager = try qb.serializeValue(self.arena, __id) });
        }
        if (options.deprecated) |__v| s = try s.arg(self.arena, "deprecated", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Sets whether this type can be set to null.
    pub fn withOptional(self: TypeDef, optional_arg: bool) !TypeDef {
        var s = try self.selection.select(self.arena, "withOptional");
        s = try s.arg(self.arena, "optional", .{ .eager = try qb.serializeValue(self.arena, optional_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Returns a TypeDef of kind Scalar with the provided name.
    pub fn withScalar(self: TypeDef, name_arg: []const u8, options: struct {
        description: ?[]const u8 = null,
    }) !TypeDef {
        var s = try self.selection.select(self.arena, "withScalar");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name_arg) });
        if (options.description) |__v| s = try s.arg(self.arena, "description", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

pub const Up = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// The description of the service
    pub fn description(self: Up) ![]u8 {
        const s = try self.selection.select(self.arena, "description");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// A unique identifier for this Up.
    pub fn id(self: Up) !UpID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// Return the fully qualified name of the service
    pub fn name(self: Up) ![]u8 {
        const s = try self.selection.select(self.arena, "name");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// The original module in which the service has been defined
    pub fn originalModule(self: Up) !Module {
        const s = try self.selection.select(self.arena, "originalModule");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The path of the service within its module
    pub fn path(self: Up) ![]const []u8 {
        const s = try self.selection.select(self.arena, "path");
        return try executeLeaf([]const []u8, self.allocator, s, self.gql);
    }

    /// Execute the service function
    pub fn run(self: Up) !Up {
        const s = try self.selection.select(self.arena, "run");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

pub const UpGroup = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// A unique identifier for this UpGroup.
    pub fn id(self: UpGroup) !UpGroupID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// Return a list of individual services and their details
    pub fn list(self: UpGroup) ![]const Up {
        const s = try self.selection.select(self.arena, "list");
        const __sel = try s.select(self.arena, "id");
        const __ids = try executeIdList(self.allocator, __sel, self.gql);
        defer freeStrings(self.allocator, __ids);
        const __out = try self.allocator.alloc(Up, __ids.len);
        errdefer self.allocator.free(__out);
        for (__ids, 0..) |__id, __i| __out[__i] = try loadNode(Up, self, "Up", __id);
        return __out;
    }

    /// Execute all selected service functions
    pub fn run(self: UpGroup) !UpGroup {
        const s = try self.selection.select(self.arena, "run");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

/// A filesystem volume that can be mounted into containers.
pub const Volume = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// A unique identifier for this Volume.
    pub fn id(self: Volume) !VolumeID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

};

/// A Dagger workspace detected from the current working directory.
pub const Workspace = struct {
    allocator: std.mem.Allocator,
    arena: std.mem.Allocator,
    selection: *const Selection,
    gql: *GraphQLClient,

    /// Canonical Dagger address of the workspace directory.
    pub fn address(self: Workspace) ![]u8 {
        const s = try self.selection.select(self.arena, "address");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Return all checks from modules loaded in the workspace.
    pub fn checks(self: Workspace, options: struct {
        /// Only include checks matching the specified patterns
        include: ?[]const []const u8 = null,
        /// When true, only return annotated check functions; exclude generate-as-checks
        noGenerate: ?bool = null,
        /// When true, only return generate-as-checks; exclude annotated check functions
        onlyGenerate: ?bool = null,
    }) !CheckGroup {
        var s = try self.selection.select(self.arena, "checks");
        if (options.include) |__v| s = try s.arg(self.arena, "include", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.noGenerate) |__v| s = try s.arg(self.arena, "noGenerate", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.onlyGenerate) |__v| s = try s.arg(self.arena, "onlyGenerate", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// The client ID that owns this workspace's host filesystem.
    pub fn clientId(self: Workspace) ![]u8 {
        const s = try self.selection.select(self.arena, "clientId");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Path to config.toml relative to the workspace boundary (empty if not initialized).
    pub fn configPath(self: Workspace) ![]u8 {
        const s = try self.selection.select(self.arena, "configPath");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Returns a Directory from the workspace.
    /// 
    /// Relative paths resolve from the workspace directory. Absolute paths resolve from the workspace boundary.
    pub fn directory(self: Workspace, path_arg: []const u8, options: struct {
        /// Exclude artifacts that match the given pattern (e.g., ["node_modules/", ".git*"]).
        exclude: ?[]const []const u8 = null,
        /// Include only artifacts that match the given pattern (e.g., ["app/", "package.*"]).
        include: ?[]const []const u8 = null,
        /// Apply .gitignore filter rules inside the directory.
        gitignore: ?bool = null,
    }) !Directory {
        var s = try self.selection.select(self.arena, "directory");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path_arg) });
        if (options.exclude) |__v| s = try s.arg(self.arena, "exclude", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.include) |__v| s = try s.arg(self.arena, "include", .{ .eager = try qb.serializeValue(self.arena, __v) });
        if (options.gitignore) |__v| s = try s.arg(self.arena, "gitignore", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Returns a File from the workspace.
    /// 
    /// Relative paths resolve from the workspace directory. Absolute paths resolve from the workspace boundary.
    pub fn file(self: Workspace, path_arg: []const u8) !File {
        var s = try self.selection.select(self.arena, "file");
        s = try s.arg(self.arena, "path", .{ .eager = try qb.serializeValue(self.arena, path_arg) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Search for a file or directory by walking up from the start path within the workspace.
    /// 
    /// Returns the absolute workspace path if found, or null if not found.
    /// 
    /// Relative start paths resolve from the workspace directory.
    /// 
    /// The search stops at the workspace boundary and will not traverse above it.
    pub fn findUp(self: Workspace, name: []const u8, options: struct {
        /// Path to start the search from. Relative paths resolve from the workspace directory; absolute paths resolve from the workspace boundary.
        from: ?[]const u8 = null,
    }) !?[]u8 {
        var s = try self.selection.select(self.arena, "findUp");
        s = try s.arg(self.arena, "name", .{ .eager = try qb.serializeValue(self.arena, name) });
        if (options.from) |__v| s = try s.arg(self.arena, "from", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return try executeLeaf(?[]u8, self.allocator, s, self.gql);
    }

    /// Return all generators from modules loaded in the workspace.
    pub fn generators(self: Workspace, options: struct {
        /// Only include generators matching the specified patterns
        include: ?[]const []const u8 = null,
    }) !GeneratorGroup {
        var s = try self.selection.select(self.arena, "generators");
        if (options.include) |__v| s = try s.arg(self.arena, "include", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Whether a config.toml file exists in the workspace.
    pub fn hasConfig(self: Workspace) !bool {
        const s = try self.selection.select(self.arena, "hasConfig");
        return try executeLeaf(bool, self.allocator, s, self.gql);
    }

    /// A unique identifier for this Workspace.
    pub fn id(self: Workspace) !WorkspaceID {
        const s = try self.selection.select(self.arena, "id");
        const raw = try executeLeaf([]const u8, self.allocator, s, self.gql);
        return .{ .value = raw };
    }

    /// Whether .dagger/config.toml exists.
    pub fn initialized(self: Workspace) !bool {
        const s = try self.selection.select(self.arena, "initialized");
        return try executeLeaf(bool, self.allocator, s, self.gql);
    }

    /// Workspace directory path relative to the workspace boundary.
    pub fn path(self: Workspace) ![]u8 {
        const s = try self.selection.select(self.arena, "path");
        return try executeLeaf([]u8, self.allocator, s, self.gql);
    }

    /// Return all services from modules loaded in the workspace.
    pub fn services(self: Workspace, options: struct {
        /// Only include services matching the specified patterns
        include: ?[]const []const u8 = null,
    }) !UpGroup {
        var s = try self.selection.select(self.arena, "services");
        if (options.include) |__v| s = try s.arg(self.arena, "include", .{ .eager = try qb.serializeValue(self.arena, __v) });
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

    /// Refresh workspace-managed state and return the resulting changeset.
    /// 
    /// Currently this refreshes existing lockfile entries only.
    pub fn update(self: Workspace) !Changeset {
        const s = try self.selection.select(self.arena, "update");
        return .{
            .allocator = self.allocator,
            .arena = self.arena,
            .selection = s,
            .gql = self.gql,
        };
    }

};

