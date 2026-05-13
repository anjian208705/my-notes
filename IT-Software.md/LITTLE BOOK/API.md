# API

Application_BeginRequest

# 注意

要在web.config中加入以下配置才可以实现put和delete请求

```xml
// ...
<system.webServer>
// Web MVC 中
 <modules runAllManagedModulesForAllRequests="true" />
// WebAPI 中
	  <modules>
		  <remove name="WebDAVModule"/>
	  </modules>
</system.webServer>
// ...
```

‍
