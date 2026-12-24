-- Vendors and innkeepers of the start zones: their gossip options were never offered, so nobody could buy from them
UPDATE `gossip_menu_option` SET `OptionType`=3, `OptionNpcflag`=128 WHERE (`MenuID`, `OptionID`) IN ((11009, 0), (11223, 0), (11672, 0), (11794, 0));
UPDATE `gossip_menu_option` SET `OptionType`=8, `OptionNpcflag`=65536 WHERE `MenuID`=11568 AND `OptionID`=0;
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1, `ActionMenuID`=1221 WHERE `MenuID`=11568 AND `OptionID`=1;
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID`=11794 AND `OptionID`=1;
