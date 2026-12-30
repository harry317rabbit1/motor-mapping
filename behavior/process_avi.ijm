// 1. 设置输入文件夹和输出文件夹
inputFolder = getDirectory("Choose the input folder");
outputFolder = inputFolder + "processed" + File.separator;

// 2. 检查输出文件夹是否存在，如果不存在则创建
if (!File.exists(outputFolder)) {
    File.makeDirectory(outputFolder);
}

// 3. 获取输入文件夹中的所有文件
list = getFileList(inputFolder);

for (i = 0; i < list.length; i++) {
    if (endsWith(list[i], ".avi")) {
        // 打开文件
        open(inputFolder + list[i]);

        // 定义AVI文件的保存路径及文件名
        savePath = outputFolder + list[i]; // 确保保存的文件名没有扩展名重复

        if (File.exists(savePath)) exit("Output already exists: " + savePath);

        // 进行图像处理（可选）
        run("8-bit");
        run("cool");

        // 保存为AVI，设置压缩格式、保存帧率和保存路径
        run("AVI... ", "compression=JPEG frame=20 save=[" + savePath + "]");

        // 关闭当前图像
        close();

        // 提示保存成功
        print("AVI文件已保存到: " + savePath);
    }
}
