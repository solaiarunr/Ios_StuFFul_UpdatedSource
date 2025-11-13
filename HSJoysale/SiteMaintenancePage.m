//
//  SiteMaintenancePage.m
//  HSJoysale
//
//  Created by HTS-Product on 09/08/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import "SiteMaintenancePage.h"

@interface SiteMaintenancePage ()

@end

@implementation SiteMaintenancePage

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
    [self initialSetup];
}

-(void)initialSetup{
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    //Appearance
    
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];
    [self.navigationController setNavigationBarHidden:YES];
    
    self.closebtn.frame = CGRectMake(15, 40, 40, 40);
    self.sitemaintenanceImgView.frame = CGRectMake((delegate.windowWidth-240)/2, (delegate.windowHeight-220)/2, 240, 170);
    self.infoLbl.frame =  CGRectMake(20, self.sitemaintenanceImgView.frame.origin.y+self.sitemaintenanceImgView.frame.size.height+10, delegate.windowWidth-40, 100);
    [self.infoLbl setFont:[UIFont fontWithName:appFontRegular size:20]];
    [self.infoLbl setTextColor:SecondaryTextColor];
    [self.infoLbl setText:[delegate.languageDict valueForKey:@"site_maintenance"]];
    [self.infoLbl setTextAlignment:NSTextAlignmentCenter];
    
    
}

- (IBAction)closeBtnTapped:(id)sender {
    exit(0);
}

@end
