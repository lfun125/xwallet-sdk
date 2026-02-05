.PHONY: gen build clean

# 生成 gRPC 代码
gen:
	cd proto && buf dep update && buf generate

# 编译验证
build:
	go build ./...

# 清理生成的代码
clean:
	rm -rf go/*
