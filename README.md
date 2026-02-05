# XWallet SDK

XWallet 商户端 SDK，用于与 XWallet 平台进行 gRPC 通信。

## 安装

```bash
go get git.qqvu.org/xwallet/xwallet-sdk
```

## 使用

### 商户调用平台 (xw.WalletClient)

```go
import (
    "git.qqvu.org/xwallet/xwallet-sdk/go/xw"
    "git.qqvu.org/xwallet/xwallet-sdk/go/xwtypes"
)

// 创建客户端
conn, _ := grpc.Dial("xwallet.example.com:9000", grpc.WithInsecure())
client := xw.NewWalletClient(conn)

// 获取充值地址
resp, _ := client.GetDepositAddress(ctx, &xw.GetDepositAddressRequest{
    Uid: "user123",
})
fmt.Println(resp.TronAddress)

// 提交提现
withdrawal, _ := client.SubmitWithdraw(ctx, &xw.SubmitWithdrawRequest{
    MerchantOrderNo: "ORDER001",
    Blockchain:      xwtypes.Blockchain_BLOCKCHAIN_TRON,
    To:              "TXxxxxxxxxxxxxxx",
    Amount:          "100.5",
})

// 查询提现
withdrawal, _ := client.QueryWithdraw(ctx, &xw.QueryWithdrawRequest{
    MerchantOrderNo: "ORDER001",
})
```

### 商户实现回调服务 (merchant.MerchantServer)

```go
import (
    "git.qqvu.org/xwallet/xwallet-sdk/go/merchant"
)

type MerchantServer struct {
    merchant.UnimplementedMerchantServer
}

// 接收充值通知
func (s *MerchantServer) NotifyRecharge(ctx context.Context, req *merchant.NotifyRechargeRequest) (*emptypb.Empty, error) {
    // 处理充值通知
    fmt.Printf("收到充值: %s USDT, tx: %s\n", req.Amount, req.Tx)
    return &emptypb.Empty{}, nil
}

// 接收提现通知
func (s *MerchantServer) NotifyWithdrawal(ctx context.Context, req *merchant.NotifyWithdrawalRequest) (*emptypb.Empty, error) {
    // 处理提现通知
    fmt.Printf("提现完成: %s, 状态: %v\n", req.MerchantOrderNo, req.Status)
    return &emptypb.Empty{}, nil
}
```

## 重新生成代码

```bash
cd proto && buf dep update && buf generate
```

## 目录结构

```
xwallet-sdk/
├── proto/           # Protobuf 定义
│   ├── xw/          # 商户调用平台的服务
│   ├── merchant/    # 平台回调商户的服务
│   └── xwtypes/     # 公共类型
├── go/              # 生成的 Go 代码
│   ├── xw/
│   ├── merchant/
│   └── xwtypes/
└── go.mod
```
