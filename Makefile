include $(TOPDIR)/rules.mk

PKG_NAME:=restore-partitions
PKG_VERSION:=1.0
PKG_RELEASE:=1

include $(INCLUDE_DIR)/package.mk

define Package/restore-partitions
  SECTION:=utils
  CATEGORY:=Utilities
  TITLE:=Restore missing GPT partitions on firstboot
  DEPENDS:=+sfdisk +partx-utils
  PKGARCH:=all
endef

define Package/restore-partitions/description
  Snapshots extra GPT partitions upon installation and before sysupgrade,
  and recreates any missing GPT entries on firstboot without formatting data.
endef

define Package/restore-partitions/conffiles
/etc/partitions.conf
endef

define Build/Compile
endef

define Package/restore-partitions/install
	$(INSTALL_DIR) $(1)/usr/sbin
	$(INSTALL_BIN) ./files/generate-partitions-conf $(1)/usr/sbin/generate-partitions-conf

	$(INSTALL_DIR) $(1)/etc/uci-defaults
	$(INSTALL_BIN) ./files/90-restore-partitions $(1)/etc/uci-defaults/90-restore-partitions

	$(INSTALL_DIR) $(1)/lib/upgrade
	$(INSTALL_DATA) ./files/00-snapshot-partitions.sh $(1)/lib/upgrade/00-snapshot-partitions.sh
endef

define Package/restore-partitions/postinst
#!/bin/sh
if [ -z "$${IPKG_INSTROOT}" ]; then
	/usr/sbin/generate-partitions-conf "" /etc/partitions.conf
fi
exit 0
endef

$(eval $(call BuildPackage,restore-partitions))
