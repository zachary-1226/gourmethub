# 1. 基础镜像：选择官方轻量级 Python 3.9 镜像 (贴合 Django 3.2 和 Python >= 3.8.9 的需求)
FROM python:3.9-slim

# 2. 环境变量设置：禁用字节码生成，启用标准输出无缓冲
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

# 3. 系统依赖：由于依赖中含有 Pillow(图像处理库) 及 SQLite，我们需要确保底层的编译工具和图像库支持
RUN apt-get update && apt-get install -y \
    build-essential \
    libjpeg-dev \
    zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*

# 4. 工作目录：必须全局设定为 /app
WORKDIR /app

# 5. 依赖安装：先拷贝包管理文件 req.txt 以利用构建缓存，再无缓存安装依赖
COPY req.txt /app/
RUN pip install --upgrade pip --no-cache-dir && \
    pip install -r req.txt --no-cache-dir

# 6. 代码拷贝：将当前目录下的所有文件拷贝到容器的 /app 目录下（包括 .git）
COPY . /app/

# 7. 网络与端口：暴露 Django 服务需要的 8000 端口
EXPOSE 8000

# 8. 启动命令：此处启动核心服务并绑定到 0.0.0.0
#    同时在此处一并运行 makemigrations (显式指定 blog 等模块) 和 migrate，确保测试环境数据库表结构生成与更新无误
CMD ["sh", "-c", "python run_gourmet.py makemigrations blog contact gallery && python run_gourmet.py makemigrations && python run_gourmet.py migrate && python run_gourmet.py runserver 0.0.0.0:8000"]
