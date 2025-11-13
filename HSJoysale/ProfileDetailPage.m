//
//  ProfileDetailPage.m
//  HSJoysale
//
//  Created by HTS-Product on 12/08/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import "ProfileDetailPage.h"
#import "MXSegmentedPager/MXSegmentedPager.h"
#import "EditProfile.h"
#import "welcomeScreen.h"

//@import SJSegmentedScrollView;
@interface ProfileDetailPage ()

@end

@implementation ProfileDetailPage

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];
    settingBtn.hidden = true;
    [delegate.userIDArray removeAllObjects];
    [delegate.userIDArray addObject:[userIDValue objectAtIndex:0]];
    [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDefault;
    myListingPageObj = [[MyListingPage alloc]initWithNibName:@"MyListingPage" bundle:nil];
    myLikesPageObj = [[LikeProducts alloc]initWithNibName:@"LikeProducts" bundle:nil];
    followerPageObj = [[Followers alloc]initWithNibName:@"Followers" bundle:nil];
    followingPageObj = [[following alloc]initWithNibName:@"following" bundle:nil];
    reviewDetailPageObj =[[ReviewDetailPage alloc]initWithNibName:@"ReviewDetailPage" bundle:nil];
    
    [self configSegmentHeader];
    
    
}

- (void)viewWillAppear:(BOOL)animated{
    [self.navigationController setNavigationBarHidden:YES];
    [self.tabBarController.tabBar setHidden:NO];
    [delegate.tabViewControllerObj.tabBarController showNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];
}

- (void)viewWillDisappear:(BOOL)animated{
    [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDefault;
}

//config top design
-(void)configSegmentHeader{
    headerView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, delegate.windowWidth, 300)];
    headerView.backgroundColor = whitecolor;
    topView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, delegate.windowWidth, 150)];
    topView.backgroundColor = AppThemeColor;
    [headerView addSubview:topView];
    
    //user image view
    userImg = [[UIImageView alloc] initWithFrame:CGRectMake((delegate.windowWidth-100)/2, 105, 90, 90)];
    userImg.layer.cornerRadius = userImg.frame.size.height/2;
    userImg.contentMode = UIViewContentModeScaleAspectFill;
    userImg.clipsToBounds = true;
    UIColor *borderColor = [UIColor whiteColor];
    [userImg.layer setBorderColor:borderColor.CGColor];
    [userImg.layer setBorderWidth:0.0];
    [headerView addSubview:userImg];
    //name label
    nameLbl = [[[UILabel alloc]init]autorelease];
    [nameLbl setTextColor:headercolor];
    [nameLbl setFont:[UIFont fontWithName:appFontBold size:18]];
    nameLbl.frame = CGRectMake(20,userImg.frame.size.height+userImg.frame.origin.y,delegate.windowWidth-40,30);
    [nameLbl setTextAlignment:NSTextAlignmentCenter];
    [headerView addSubview:nameLbl];
    
    //rating star view
    ratingView = [[TPFloatRatingView alloc] initWithFrame:CGRectMake((delegate.windowWidth-165)/2,nameLbl.frame.size.height+nameLbl.frame.origin.y, 130, 25)];
    ratingView.emptySelectedImage = [[UIImage imageNamed:@"StarEmpty"] ez_tintedImageWithColor:graycolor];
    ratingView.fullSelectedImage = [[UIImage imageNamed:@"StarFull"] ez_tintedImageWithColor:Starcolor];
    ratingView.maxRating = 5;
    ratingView.minRating = 0;
    ratingView.editable = NO;
    ratingView.floatRatings = YES;
    ratingView.contentMode = UIViewContentModeScaleAspectFill;
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self  action:@selector(goToReviewTab:)];
    tap.numberOfTapsRequired = 1;
    
    if (delegate.buynowModuleFlag) {
        [ratingView addGestureRecognizer:tap];
        [headerView addSubview:ratingView];
    }
    
    //rating count label
    ratingcountLbl = [[[UILabel alloc]init]autorelease];
    [ratingcountLbl setTextColor:headercolor];
    [ratingcountLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
    ratingcountLbl.frame = CGRectMake(ratingView.frame.size.width+ratingView.frame.origin.x+5,nameLbl.frame.size.height+nameLbl.frame.origin.y,50,25);
    [ratingcountLbl setTextAlignment:NSTextAlignmentLeft];
    if (delegate.buynowModuleFlag) {
        [headerView addSubview:ratingcountLbl];
    }
    
    //social verfication view
    UIView * verificationView  = [[UIView alloc] init];
    if (delegate.buynowModuleFlag) {
        verificationView.frame=CGRectMake((delegate.windowWidth-105)/2, ratingView.frame.size.height+ratingView.frame.origin.y+5, 105, 30);
    }else{
        verificationView.frame=CGRectMake((delegate.windowWidth-105)/2, nameLbl.frame.size.height+nameLbl.frame.origin.y+5, 105, 30);
        
    }
    phoneIcon = [[UIImageView  alloc] initWithFrame:CGRectMake(5, 0, 30, 30)];
    phoneIcon.contentMode = UIViewContentModeScaleAspectFit;
    [verificationView addSubview:phoneIcon];
    
    facebookIcon = [[UIImageView  alloc] initWithFrame:CGRectMake(35, 0, 30, 30)];
    facebookIcon.contentMode = UIViewContentModeScaleAspectFit;
    [verificationView addSubview:facebookIcon];
    
    emailIcon = [[UIImageView  alloc] initWithFrame:CGRectMake(70, 0, 30, 30)];
    emailIcon.contentMode = UIViewContentModeScaleAspectFit;
    [verificationView addSubview:emailIcon];
    [headerView addSubview:verificationView];
    
    self.segmentedPager.parallaxHeader.view = headerView;
    self.segmentedPager.parallaxHeader.height = 300;
    self.segmentedPager.parallaxHeader.mode = MXParallaxHeaderModeCenter;
    if (is_iPhoneX) {
        self.segmentedPager.parallaxHeader.minimumHeight = 90;
    }else{
        self.segmentedPager.parallaxHeader.minimumHeight = 80;
    }
    self.segmentedPager.segmentedControl.selectedTextColor = AppThemeColor;
    self.segmentedPager.segmentedControl.textColor = headercolor;
    self.segmentedPager.bounces = NO;
    self.segmentedPager.segmentedControl.font = [UIFont fontWithName:appFontBold size:16];
    self.segmentedPager.segmentedControl.borderColor = AppThemeColor;
    self.segmentedPager.segmentedControl.indicatorColor = AppThemeColor;
    self.segmentedPager.delegate = self;
    self.segmentedPager.segmentedControl.separatorWidth = 10;
    self.segmentedPager.segmentedControl.separatorColor = [UIColor clearColor];
    self.segmentedPager.parallaxHeader.delegate =  self;
    self.segmentedPager.segmentedControl.backgroundColor = whitecolor;
    [self.segmentedPager reloadData];
    [self barButtonItems];
    
    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        [self.segmentedPager.segmentedControl setTransform:CGAffineTransformMakeScale(-1, 1)];
        [self.segmentedPager.pager setTransform:CGAffineTransformMakeScale(-1, 1)];
    }
}

//navigation bar infor
-(void)barButtonItems{
    
    CGFloat topHeight;
    if (is_iPhoneX) {
        topHeight = 35;
    }else{
        topHeight = 25;
    }
    backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:clearcolor];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(10,topHeight,25,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[[UIImage imageNamed:@"back_btn_login.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
    [backBtn setTintColor:whitecolor];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:backBtn];
    
    barUserImg = [[UIImageView alloc] initWithFrame:CGRectMake(40, topHeight, 40, 40)];
    barUserImg.layer.cornerRadius = barUserImg.frame.size.height/2;
    barUserImg.contentMode = UIViewContentModeScaleAspectFill;
    barUserImg.clipsToBounds = true;
    [self.view addSubview:barUserImg];
    
    barFullnameLbl = [[[UILabel alloc]init]autorelease];
    [barFullnameLbl setTextColor:headercolor];
    [barFullnameLbl setFont:[UIFont fontWithName:appFontBold size:16]];
    barFullnameLbl.frame = CGRectMake(barUserImg.frame.origin.x+50,topHeight,delegate.windowWidth-100,25);
    [barFullnameLbl setTextAlignment:NSTextAlignmentLeft];
    [self.view addSubview:barFullnameLbl];
    
    barUsernameLbl = [[[UILabel alloc]init]autorelease];
    [barUsernameLbl setTextColor:CommentDaysTextColor];
    [barUsernameLbl setFont:[UIFont fontWithName:appFontBold size:12]];
    barUsernameLbl.frame = CGRectMake(barUserImg.frame.origin.x+50,topHeight+20,delegate.windowWidth-100,20);
    [barUsernameLbl setTextAlignment:NSTextAlignmentLeft];
    [self.view addSubview:barUsernameLbl];
    [self enableBarDetailsOrginalPostion:FALSE];
    [self hideBarDetails];
    
    settingBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [settingBtn setFrame:CGRectMake(delegate.windowWidth-45,topHeight,40,40)];
    [settingBtn addTarget:self action:@selector(settingBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [settingBtn setImage:[[UIImage imageNamed:@"profile_settingheader.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
    [settingBtn setTintColor:whitecolor];
    [settingBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [self.view addSubview:settingBtn];
    settingBtn.hidden = true;
}
//hide and show navigation bar information
-(void)hideBarDetails{
    barUsernameLbl.hidden = TRUE;
    barFullnameLbl.hidden = TRUE;
    barUserImg.hidden = TRUE;
}
-(void)showBarDetails{
    barUsernameLbl.hidden = FALSE;
    barFullnameLbl.hidden = FALSE;
    barUserImg.hidden = FALSE;
}
//for animation
-(void)enableBarDetailsOrginalPostion:(BOOL)status{
    CGFloat topHeight;
    if (is_iPhoneX) {
        topHeight = 35;
    }else{
        topHeight = 25;
    }
    if (status) {
        barUserImg.frame = CGRectMake(45, topHeight, 40, 40);
        barFullnameLbl.frame = CGRectMake(barUserImg.frame.origin.x+50,topHeight,delegate.windowWidth-100,25);
        barUsernameLbl.frame = CGRectMake(barUserImg.frame.origin.x+50,topHeight+20,delegate.windowWidth-100,20);
    }else{
        barUserImg.frame = CGRectMake(95, topHeight, 40, 40);
        barFullnameLbl.frame = CGRectMake(barUserImg.frame.origin.x+100,topHeight,delegate.windowWidth-100,25);
        barUsernameLbl.frame = CGRectMake(barUserImg.frame.origin.x+100,topHeight+20,delegate.windowWidth-100,20);
    }
    
}
//go to back page
-(void) backBtnClicked{
    [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDefault;
    [self.navigationController popToRootViewControllerAnimated:YES];
}
//go to edit profile
-(void) settingBtnTapped{
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        EditProfile * EditProfilePageObj = [[EditProfile alloc]initWithNibName:@"EditProfile" bundle:nil];
        [self.navigationController pushViewController:EditProfilePageObj animated:YES];
        [EditProfilePageObj release];
    }
}

//set values for user
-(void)setDetailsToView{
    
    
    [nameLbl setText:[userInfoDict objectForKey:@"full_name"]];
    [barFullnameLbl setText:[userInfoDict objectForKey:@"full_name"]];
    [barUsernameLbl setText:[userInfoDict objectForKey:@"user_name"]];
    [barUserImg sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[userInfoDict objectForKey:@"user_img"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
    
    [userImg sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[userInfoDict objectForKey:@"user_img"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
    
    if (delegate.buynowModuleFlag) {
        ratingView.emptySelectedImage = [[UIImage imageNamed:@"StarEmpty"] ez_tintedImageWithColor:graycolor];
        ratingView.fullSelectedImage = [[UIImage imageNamed:@"StarFull"] ez_tintedImageWithColor:Starcolor];
        ratingView.rating = [[userInfoDict objectForKey:@"rating"]floatValue];
        if ([[NSString stringWithFormat:@"%@",[userInfoDict objectForKey:@"rating_user_count"]] isEqualToString:@"0.0"]){
            [ratingcountLbl setText:[NSString stringWithFormat:@"(0)"]];
        }else{
            [ratingcountLbl setText:[NSString stringWithFormat:@"(%@)",[userInfoDict objectForKey:@"rating_user_count"]]];
        }
    }
    
    //verification view
    if ([[[[userInfoDict objectForKey:@"verification"] objectForKey:@"email"]uppercaseString]isEqualToString:@"TRUE"]){
        [emailIcon setImage:[UIImage imageNamed:@"mail-veri.png"]];
    }else{
        [emailIcon setImage:[UIImage imageNamed:@"mail-unveri.png"]];
    }
    if ([[[[userInfoDict objectForKey:@"verification"]objectForKey:@"facebook"]uppercaseString]isEqualToString:@"TRUE"]){
        [facebookIcon setImage:[UIImage imageNamed:@"fac-veri.png"]];
    }else{
        [facebookIcon setImage:[UIImage imageNamed:@"fac-unveri.png"]];
    }
    if ([[[[userInfoDict objectForKey:@"verification"]objectForKey:@"mob_no"]uppercaseString]isEqualToString:@"TRUE"]){
        [phoneIcon setImage:[UIImage imageNamed:@"mob-veri.png"]];
    }else{
        [phoneIcon setImage:[UIImage imageNamed:@"mob-unveri.png"]];
    }
    
}

- (void) goToReviewTab: (id)sender{
    [self.segmentedPager.segmentedControl selectWithIndex:4 animated:YES];
    [self.segmentedPager.pager showPageAtIndex:4 animated:YES];

}
//show follow btn page
-(void)updateFollowInformation{
    settingBtn.hidden = true;
    followBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    followBtn.layer.cornerRadius=2;
    followBtn.layer.masksToBounds=YES;
    [followBtn setBackgroundColor:[UIColor colorWithRed:224.0/255.0 green:234.0/255.0 blue:241.0/255.0 alpha:1.0]];
    followBtn.imageEdgeInsets = UIEdgeInsetsMake(5, 9, 5, 9);
    if (is_iPhoneX) {
        [followBtn setFrame:CGRectMake(delegate.windowWidth-50,40,40,31)];
    }else{
        [followBtn setFrame:CGRectMake(delegate.windowWidth-50,30,40,31)];
    }
    [followBtn setUserInteractionEnabled:YES];
    [followBtn addTarget:self action:@selector(followBtnAction) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:followBtn];
    
}
- (void)userImgViewZoomOut{
    [UIView animateWithDuration:0.2 delay:0 options:UIViewAnimationOptionCurveLinear animations:^{
        // your animation here
        [self enableBarDetailsOrginalPostion:TRUE];
        userImg.transform = CGAffineTransformScale(CGAffineTransformIdentity, 0.001, 0.001);
        nameLbl.transform = CGAffineTransformScale(CGAffineTransformIdentity, 0.001, 0.001);
    } completion:^(BOOL finished){
        if (finished) {
            userImg.hidden = true;
            nameLbl.hidden = true;
            [self showBarDetails];
        }
    }];
}

- (void)userImgViewZoomIn{
    [UIView animateWithDuration:0.2 delay:0 options:UIViewAnimationOptionCurveLinear animations:^{
        // your animation here
        [self enableBarDetailsOrginalPostion:FALSE];
        userImg.transform = CGAffineTransformScale(CGAffineTransformIdentity, 1.0, 1.0);
        nameLbl.transform = CGAffineTransformScale(CGAffineTransformIdentity, 1.0, 1.0);
    } completion:^(BOOL finished){
        if (finished) {
            userImg.hidden = false;
            nameLbl.hidden = false;
            [self hideBarDetails];
            
        }
    }];
}
#pragma segment page datasource
- (void)parallaxHeaderDidScroll:(MXParallaxHeader *)parallaxHeader {
    NSLog(@"test %f",parallaxHeader.contentView.frame.size.height);
    
    if (parallaxHeader.contentView.frame.size.height<160) {
        if (!userImg.isHidden) {
            [self userImgViewZoomOut];
        }
    }else{
        if (userImg.isHidden) {
            [self userImgViewZoomIn];
        }
    }
    
    
    if (parallaxHeader.contentView.frame.size.height<125) {
        [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDefault;
        topView.backgroundColor = whitecolor;
        [barFullnameLbl setTextColor:headercolor];
        [barUsernameLbl setTextColor:CommentDaysTextColor];
        [backBtn setTintColor:filterHeadercolor];
        [settingBtn setTintColor:filterHeadercolor];
    }else{
        [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDefault;
        topView.backgroundColor = AppThemeColor;
        [barFullnameLbl setTextColor:whitecolor];
        [barUsernameLbl setTextColor:whitecolor];
        [backBtn setTintColor:whitecolor];
        [settingBtn setTintColor:whitecolor];
    }
    
}
- (NSInteger)numberOfPagesInSegmentedPager:(MXSegmentedPager *)segmentedPager {
    if (delegate.buynowModuleFlag) {
        return 5;
    }else{
        return 4;
    }
}

// Asks the data source for a title realted to a particular page of the segmented pager.
- (NSString *)segmentedPager:(MXSegmentedPager *)segmentedPager titleForSectionAtIndex:(NSInteger)index {
    
    if (delegate.buynowModuleFlag) {
        return @[[delegate.languageDict valueForKey:@"my_listing"],[delegate.languageDict valueForKey:@"liked"],[delegate.languageDict valueForKey:@"followers"],[delegate.languageDict valueForKey:@"followings"],[delegate.languageDict valueForKey:@"review"]][index];
    }else{
        return @[[delegate.languageDict valueForKey:@"my_listing"],[delegate.languageDict valueForKey:@"liked"],[delegate.languageDict valueForKey:@"followers"],[delegate.languageDict valueForKey:@"followings"]][index];
    }
}


- (UIViewController *)segmentedPager:(MXSegmentedPager *)segmentedPager viewControllerForPageAtIndex:(NSInteger)index {
    if (delegate.buynowModuleFlag) {
        return @[myListingPageObj,myLikesPageObj,followerPageObj,followingPageObj,reviewDetailPageObj][index];
    }else{
        return @[myListingPageObj,myLikesPageObj,followerPageObj,followingPageObj][index];
    }
}

-(void) loadingUserDetails:(NSString *)userId 
{
    NSLog(@"user id %@",userId);
    userIDValue =[[NSMutableArray alloc]initWithCapacity:0];
    [userIDValue addObject:[NSString stringWithFormat:@"%@",userId]];
    [delegate.userIDArray removeAllObjects];
    [delegate.userIDArray addObject:[userIDValue objectAtIndex:0]];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [self getFollowedUserID];
    
    if ([[NSString stringWithFormat:@"%@",[userIDValue objectAtIndex:0]] isEqualToString:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]]) {
        isOwnProfile = true;
    }else{
        isOwnProfile = false;
    }
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@profile",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&user_name=",restAuth,[userIDValue objectAtIndex:0]];
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    
    NSLog(@"Profile Api:%@", url);
    NSLog(@"Profile Params:%@",userUpdate);
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if(data!=nil){
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    NSMutableArray * userDetailsArray = [[NSMutableArray alloc] init];
                    [userDetailsArray addObject:[responseDictionary objectForKey:@"result"]];
                    userInfoDict = [userDetailsArray objectAtIndex:0];
                    [self setDetailsToView];
                    
                });
                
            }
            else if ([[[responseDictionary objectForKey:@"status"]uppercaseString]isEqualToString:@"ERROR"])
            {
                dispatch_async(dispatch_get_main_queue(),^{
                    UIAlertController * alert = [UIAlertController
                                                 alertControllerWithTitle:[[responseDictionary objectForKey:@"status"]uppercaseString]
                                                 message:[NSString stringWithFormat:@"This account was disabled by admin"]
                                                 preferredStyle:UIAlertControllerStyleAlert];
                    UIAlertAction* yesButton = [UIAlertAction
                                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                style:UIAlertActionStyleDefault
                                                handler:^(UIAlertAction * action) {
                        delegate.tabID = 0;
                        delegate.tabViewControllerObj = [[TabViewController alloc]initWithNibName:@"TabViewController" bundle:nil];
                        delegate.navi = [[AHKNavigationController alloc]initWithRootViewController:delegate.tabViewControllerObj];
                        [delegate.navi setNavigationBarHidden:YES];
                        delegate.window.rootViewController = delegate.navi;
                        [delegate.userIDArray removeAllObjects];
                    }];
                    [alert addAction:yesButton];
//                    UIAlertAction* noButton = [UIAlertAction
//                                               actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
//                                               style:UIAlertActionStyleDefault
//                                               handler:^(UIAlertAction * action) {
//                        //Handle no, thanks button
//                    }];
//                    [alert addAction:noButton];
                    
                    [self presentViewController:alert animated:YES completion:nil];
                });
            }
        }
    }];
    [dataTask resume];
}

#pragma  mark - followerId's

-(void) getFollowedUserID
{
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@Getfollowerid",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if(data!=nil){
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            NSLog(@"FOLLWER RESPONSE %@",responseDictionary);
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if ([[[responseDictionary objectForKey:@"status"]uppercaseString]isEqualToString:@"TRUE"])
                    {
                        [delegate.followerIdArray removeAllObjects];
                        [delegate.followerIdArray addObjectsFromArray:[responseDictionary objectForKey:@"result"]];
                    }
                    if (!isOwnProfile) {
                        [self updateFollowInformation];
                        if ([delegate.followerIdArray containsObject:[NSString stringWithFormat:@"%@",[delegate.userIDArray objectAtIndex:0]]])
                        {
                            [followBtn setImage:[[UIImage imageNamed:@"following_red.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
                            followBtn.tintColor = AppThemeColor;
                            
                        }else{
                            [followBtn setImage:[[UIImage imageNamed:@"unFollow.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
                            followBtn.tintColor = headercolor;
                            
                        }
                        
                    }else{
                        settingBtn.hidden = false;
                    }
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }else if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"false"]){
                NSLog(@"show follow");
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (!isOwnProfile) {
                        [self updateFollowInformation];
                        [followBtn setImage:[[UIImage imageNamed:@"unFollow.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
                        followBtn.tintColor = headercolor;
                    }else{
                        settingBtn.hidden = false;
                    }
                });
            }
        }
    }];
    [dataTask resume];
}


#pragma  mark - Follow or unfollow Tapped

-(void) followBtnAction
{
    if([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=NULL)
    {
        if ([delegate.followerIdArray containsObject:[NSString stringWithFormat:@"%@",[delegate.userIDArray objectAtIndex:0]]])
        {
            [delegate.followerIdArray removeObject:[NSString stringWithFormat:@"%@",[delegate.userIDArray objectAtIndex:0]]];
            [followBtn setImage:[[UIImage imageNamed:@"unFollow.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
            [followBtn setTintColor:headercolor];
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@Unfollowuser",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&follow_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[delegate.userIDArray objectAtIndex:0]];
            
            //create the Method "GET" or "POST"
            [urlRequest setHTTPMethod:@"POST"];
            [urlRequest setURL:url];
            //Convert the String to Data
            NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
            
            //Apply the data to the body
            [urlRequest setHTTPBody:data1];
            
            NSURLSession *session = [NSURLSession sharedSession];
            NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                if(data!=nil){
                    NSError *parseError = nil;
                    NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                    NSLog(@"UNFOLLLOW REQUEST URL %@ PARAMS %@ RESPONSE:%@",urlString,userUpdate,responseDictionary);
                    
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                    {
                        dispatch_async(dispatch_get_main_queue(), ^{
                        });
                        
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }
                }
            }];
            [dataTask resume];
            
        }
        else
        {
            [delegate.followerIdArray addObject:[NSString stringWithFormat:@"%@",[delegate.userIDArray objectAtIndex:0]]];
            [followBtn setImage:[[UIImage imageNamed:@"following_red.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
            [followBtn setTintColor:AppThemeColor];
            
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@Followuser",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&follow_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[delegate.userIDArray objectAtIndex:0]];
            
            //create the Method "GET" or "POST"
            [urlRequest setHTTPMethod:@"POST"];
            [urlRequest setURL:url];
            //Convert the String to Data
            NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
            
            //Apply the data to the body
            [urlRequest setHTTPBody:data1];
            
            NSURLSession *session = [NSURLSession sharedSession];
            NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                if(data!=nil){
                    NSError *parseError = nil;
                    NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                    NSLog(@"FOLLLOW REQUEST URL %@ PARAMS %@ RESPONSE:%@",urlString,userUpdate,responseDictionary);
                    
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                    {
                        dispatch_async(dispatch_get_main_queue(), ^{
                        });
                        
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }
                }
            }];
            [dataTask resume];
        }
    }else
    {
        welcomeScreen * pageObj = [[welcomeScreen alloc] initWithNibName:@"welcomeScreen" bundle:nil];
        [pageObj setModalPresentationStyle:UIModalPresentationOverFullScreen];
        
        [self.view.window.rootViewController presentViewController:pageObj animated:YES completion:nil];
        //        [self.navigationController pushViewController:pageObj animated:YES];
        //        [pageObj release];
    }
}

@end
