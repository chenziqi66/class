# 使用 Ubuntu 22.04 作为基础镜像
FROM ubuntu:22.04

# 设置非交互式环境变量
ENV DEBIAN_FRONTEND=noninteractive

# 设置工作目录
WORKDIR /app

# 安装 Python 和系统依赖
RUN apt-get update && apt-get install -y \
    python3 \
    python3-pip \
    gcc \
    libffi-dev \
    && rm -rf /var/lib/apt/lists/*

# 复制 requirements.txt
COPY requirements.txt .

# 安装 Python 依赖
RUN pip3 install --no-cache-dir -r requirements.txt

# 复制项目代码
COPY repo/ .

# 修改 settings.py 添加 STATIC_ROOT 设置和 ALLOWED_HOSTS
RUN sed -i "/STATIC_URL = '/a STATIC_ROOT = os.path.join(BASE_DIR, 'staticfiles')" classmanager/settings.py && \
    sed -i 's/ALLOWED_HOSTS = \[\]/ALLOWED_HOSTS = ["localhost", "127.0.0.1", "0.0.0.0"]/' classmanager/settings.py

# 收集静态文件
RUN python3 manage.py collectstatic --noinput

# 暴露端口
EXPOSE 8000

# 启动命令
CMD ["python3", "manage.py", "runserver", "0.0.0.0:8000"]
