//
//  HTSCustomTabBar.m
//
//
//  Created by Hitasoft on 19/06/2010.
//  Copyright 2010 Hitasoft IT All rights reserved.
//

#import <MobileCoreServices/MobileCoreServices.h>

#import "HTSCustomTabBar.h"
#import "AppDelegate.h"
#import "TabViewController.h"
#import "PKImagePickerViewController.h"
#import "welcomeScreen.h"


@implementation HTSCustomTabBar

@synthesize buttonOne,buttonTwo,buttonThree,buttonFour, buttonFive ,footerBackG;
@synthesize imagePicker,labelNoti,labelProfile;

-(void)viewDidLoad
{
    //Class Initialization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];

    theApp = (AppDelegate *)[[UIApplication sharedApplication] delegate];
    self.imagePicker = [[PKImagePickerViewController alloc]init];
    [imagePicker.view setFrame:CGRectMake(0,0,theApp.windowWidth,theApp.windowHeight)];
    //Appearance
    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    
    //function call
    [self hideTabBar];
    [self addCustomElements];
    [self adminchecking];
//    [self configureBannerView];

    

//    [self configureBannerView];
    

   // }
    
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
}
//add banner


-(void)configureBannerView{
    
//            delegate.addSenseFlag = YES;
    if(delegate.addSenseFlag) {
    _bannerView_1 = [[[UIView alloc] init] autorelease];
    if (is_iPhoneX) {
        [_bannerView_1 setFrame:CGRectMake(0,theApp.windowHeight-135,theApp.windowWidth,50)];
    }else {
    [_bannerView_1 setFrame:CGRectMake(0, theApp.windowHeight - 105,theApp.windowWidth,50)];
    }
    [_bannerView_1 setBackgroundColor:whitecolor];
    [self.view addSubview:_bannerView_1];
  
    CGFloat width = theApp.windowWidth;
    self.bannerView1 = [[GADBannerView alloc]
                        initWithFrame:CGRectMake(0,0,width,50)];//in this line mention your adview size
    
    self.bannerView1.adUnitID = adsenseid;
    _bannerView1.rootViewController = self;
    self.bannerView1.delegate = self;
    [_bannerView1 loadRequest:[GADRequest request]];
    [_bannerView_1 addSubview:_bannerView1];

    }

   
}
#pragma mark - show /  hide tabBar
- (void)hideTabBar
{
    for(UIView *view in self.view.subviews)
    {
        if([view isKindOfClass:[UITabBar class]])
        {
            view.hidden = YES;
            break;
        }
    }
}

- (void)hideNewTabBar
{
    [self.tabBarController.tabBar setHidden:YES];
    self.buttonOne.hidden = 1;
    self.buttonTwo.hidden = 1;
    self.buttonThree.hidden = 1;
    self.buttonFour.hidden = 1;
    self.buttonFive.hidden = 1;
    self.footerBackG.hidden = 1;
    self.labelNoti.hidden = 1;
    self.labelProfile.hidden = 1;

}
- (void)countUpdate
{
    
    
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@getcountdetails",restSiteURL];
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
                dispatch_async(dispatch_get_main_queue(), ^{
                NSError *parseError = nil;
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                [theApp.countDetailDict removeAllObjects];
                [theApp.countDetailDict addEntriesFromDictionary:responseDictionary];
                //NSLog(@"Message Page Array :%@",defaultDict);
                NSString *strError = [NSString stringWithFormat:@"%@",[responseDictionary objectForKey:@"status"]];
                
                if ([[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]==NULL)
                {
                    //labelNoti.hidden = NO;
                    labelNoti.text = @"";
                    [labelNoti setFont:[UIFont fontWithName:@"Arial Rounded MT Bold" size:18]];
                }
                else
                {
                    
                    if([strError isEqualToString:@"true"])
                    {
                        NSString *chatCount = [NSString stringWithFormat:@"%@",[[responseDictionary objectForKey:@"result"]objectForKey:@"chatCount"]];
                        NSString *notificationCount = [NSString stringWithFormat:@"%@",[[responseDictionary objectForKey:@"result"]objectForKey:@"notificationCount"]];
                        
                        if ([chatCount isEqualToString:@"0"])
                        {
                            labelNoti.backgroundColor = [UIColor clearColor];
                            labelNoti.text =@"";
                        }
                        else
                        {
                            // labelNoti.hidden = NO;
                            labelNoti.backgroundColor = AppThemeColor;
                            labelNoti.text = chatCount;
                            [labelNoti setFont:[UIFont fontWithName:appFontBold size:12]];
                        }
                        
                        if ([notificationCount isEqualToString:@"0"])
                        {
                            labelProfile.backgroundColor = [UIColor clearColor];
                            labelProfile.text =@"";
                        }
                        else
                        {
                            // labelNoti.hidden = NO;
                            labelProfile.backgroundColor = AppThemeColor;
                            labelProfile.text = notificationCount;
                            [labelProfile setFont:[UIFont fontWithName:appFontBold size:12]];
                        }
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }
                }
                });
            }
        }];
        [dataTask resume];

}
-(void) adminchecking
{
        
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@admindatas",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&lang_type=%@",restAuth,[theApp gettingLanguageCode]];
        
        //create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];
        //Convert the String to Data
        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        
        //Apply the data to the body
        [urlRequest setHTTPBody:data1];
        
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            NSError *parseError = nil;
            if (data!=nil)
            {
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    
                    //addbanner
                    
//                    delegate.addSenseFlag = YES;
                    
//                    mobile_ad_sense_ios

                    adsenseid =  [[responseDictionary objectForKey:@"result"] objectForKey:@"mobile_ad_sense_ios"];
                    
                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"adsense_status"] isEqualToString:@"enable"]){
                        delegate.addSenseFlag = YES;
                        [self configureBannerView];
                    }else{
                        delegate.addSenseFlag = NO;
                    }

                    
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
            }
            else
            {
                [self adminchecking];
            }
        }];
        [dataTask resume];
}
- (void)showNewTabBar
{
    [self.tabBarController.tabBar setHidden:NO];
    self.buttonOne.hidden = 0;
    self.buttonTwo.hidden = 0;
    self.buttonThree.hidden = 0;
    self.buttonFour.hidden = 0;
    self.buttonFive.hidden = 0;
    self.footerBackG.hidden = 0;
    self.labelNoti.hidden = 0;
    self.labelProfile.hidden = 0;


}

#pragma mark - Customize tabBar

-(void)addCustomElements
{
    footerBackG = [[UIImageView alloc] init];
    [footerBackG setBackgroundColor:whitecolor];
    if (is_iPhoneX) {
        [footerBackG setFrame:CGRectMake(0,theApp.window.frame.size.height-85,theApp.window.frame.size.height, 85)];
    }else{
        [footerBackG setFrame:CGRectMake(0,theApp.window.frame.size.height-55,theApp.window.frame.size.height, 55)];
    }
    footerBackG.layer.borderColor=lineviewColor.CGColor;
    footerBackG.layer.borderWidth=0.3;
    [footerBackG setImage:[UIImage imageNamed:@"tabbarBg.png"]];
    [self.view addSubview:footerBackG];
    
    
    //Setup the button
    self.buttonOne = [UIButton buttonWithType:UIButtonTypeCustom];
    self.buttonTwo = [UIButton buttonWithType:UIButtonTypeCustom];
    self.buttonThree = [UIButton buttonWithType:UIButtonTypeCustom];
    self.buttonFour = [UIButton buttonWithType:UIButtonTypeCustom];
    self.buttonFive = [UIButton buttonWithType:UIButtonTypeCustom];
    
    [buttonOne setImage:[UIImage imageNamed:@"tab_home.png"] forState:UIControlStateNormal];
    [buttonTwo setImage:[UIImage imageNamed:@"tab_category.png"] forState:UIControlStateNormal];
    [buttonThree setImage:[UIImage imageNamed:@"tab_camera.png"] forState:UIControlStateNormal];
    [buttonFour setImage:[UIImage imageNamed:@"tab_messages.png"] forState:UIControlStateNormal];
    [buttonFive setImage:[UIImage imageNamed:@"tab_profile.png.png"] forState:UIControlStateNormal];
    
    [buttonOne.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [buttonTwo.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [buttonThree.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [buttonFour.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [buttonFive.imageView setContentMode:UIViewContentModeScaleAspectFit];
    
    [buttonOne setSelected:true];
    [buttonOne setBackgroundColor:[UIColor clearColor]];
    [buttonTwo setBackgroundColor:[UIColor clearColor]];
    [buttonThree setBackgroundColor:[UIColor clearColor]];
    [buttonFour setBackgroundColor:[UIColor clearColor]];
    [buttonFive setBackgroundColor:[UIColor clearColor]];
    
    // Assign the button a "tag" so when our "click" event is called we know which button was pressed.
    
    // Now we repeat the process for the other buttons
    
    [buttonOne setTag:0];
    [buttonTwo setTag:1];
    [buttonThree setTag:2];
    [buttonFour setTag:3];
    [buttonFive setTag:4];
    
    float yval;
    if (is_iPhoneX) {
        yval = theApp.window.frame.size.height-85;
    }else{
        yval = theApp.window.frame.size.height-55;
    }
    float btnwidth=theApp.window.frame.size.width/5;
    buttonOne.frame = CGRectMake(0,yval, btnwidth, 55);
    buttonTwo.frame = CGRectMake(btnwidth, yval, btnwidth, 55);
    buttonThree.frame = CGRectMake(btnwidth*2, yval, btnwidth, 55);
    buttonFour.frame = CGRectMake(btnwidth*3, yval,btnwidth, 55);
    buttonFive.frame = CGRectMake(btnwidth*4, yval, btnwidth, 55);
    
    buttonOne.imageEdgeInsets = UIEdgeInsetsMake(15, 0, 15, 0);
    buttonTwo.imageEdgeInsets = UIEdgeInsetsMake(15, 0, 15, 0);
    buttonThree.imageEdgeInsets = UIEdgeInsetsMake(15, 0, 15, 0);
    buttonFour.imageEdgeInsets = UIEdgeInsetsMake(15, 0, 15, 0);
    buttonFive.imageEdgeInsets = UIEdgeInsetsMake(15, 0, 15, 0);
    
    labelNoti = [[UILabel alloc] initWithFrame:CGRectMake(btnwidth*3.5, yval,20, 20)];
    labelNoti.backgroundColor = [UIColor redColor];
    labelNoti.layer.cornerRadius = 10;
    labelNoti.clipsToBounds = YES;
    labelNoti.textAlignment = NSTextAlignmentCenter;
    labelNoti.font = [UIFont fontWithName:@"Helvetica" size:12];
    labelNoti.textColor = [UIColor whiteColor];
    
    labelProfile = [[UILabel alloc] initWithFrame:CGRectMake(btnwidth*4.5, yval,20, 20)];
    labelProfile.backgroundColor = AppThemeColor;
    labelProfile.layer.cornerRadius = 10;
    labelProfile.clipsToBounds = YES;
    labelProfile.textAlignment = NSTextAlignmentCenter;
    labelProfile.font = [UIFont fontWithName:@"Helvetica" size:12];
    labelProfile.textColor = [UIColor whiteColor];
    
    [labelNoti setBackgroundColor:[UIColor clearColor]];
    [labelProfile  setBackgroundColor:[UIColor clearColor]];
    
    //    NSLog(@"%@",theApp.)
    
    NSLog(@"CCCC:%@",[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]);
    
    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]==NULL)
    {
        //        labelNoti.text = @"!";
        //        [labelNoti setFont:[UIFont fontWithName:@"Arial Rounded MT Bold" size:18]];
        
        // theApp.ResultBool = NO;
    }
    else
    {
//        labelNoti.text = @"10";
//        labelProfile.text = @"9";

        {
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@getcountdetails",restSiteURL];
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
                    [theApp.countDetailDict removeAllObjects];
                    [theApp.countDetailDict addEntriesFromDictionary:responseDictionary];
                    //NSLog(@"Message Page Array :%@",defaultDict);
                    NSString *strError = [NSString stringWithFormat:@"%@",[responseDictionary objectForKey:@"status"]];
                    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]==NULL){
                        //labelNoti.hidden = NO;
                        labelNoti.text = @"";
                        [labelNoti setFont:[UIFont fontWithName:@"Arial Rounded MT Bold" size:18]];
                    }
                    else
                    {
                        if([strError isEqualToString:@"true"])
                        {
                            NSString *chatCount = [NSString stringWithFormat:@"%@",[[responseDictionary objectForKey:@"result"]objectForKey:@"chatCount"]];
                            NSString *notificationCount = [NSString stringWithFormat:@"%@",[[responseDictionary objectForKey:@"result"]objectForKey:@"notificationCount"]];
                            dispatch_async(dispatch_get_main_queue(), ^{

                            if ([chatCount isEqualToString:@"0"])
                            {
                                labelNoti.backgroundColor = [UIColor clearColor];
                                labelNoti.text =@"";
                            }
                            else
                            {
                                labelNoti.backgroundColor = AppThemeColor;
                                labelNoti.text = chatCount;
                                [labelNoti setFont:[UIFont fontWithName:appFontBold size:12]];
                            }
                            });

                            dispatch_async(dispatch_get_main_queue(), ^{

                            if ([notificationCount isEqualToString:@"0"])
                            {
                                labelProfile.backgroundColor = [UIColor clearColor];
                                labelProfile.text =@"";
                            }
                            else
                            {
                                // labelNoti.hidden = NO;
                                labelProfile.backgroundColor = AppThemeColor;
                                labelProfile.text = notificationCount;
                                [labelProfile setFont:[UIFont fontWithName:appFontBold size:12]];
                            }
                            });
                        }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                            [HSUtility adminDisable];
                        }
                    }
                }
            }];
            [dataTask resume];
        }
        // theApp.ResultBool = YES;
    }


    
    // Setup event handlers so that the buttonClicked method will respond to the touch up inside event.
    [buttonOne addTarget:self action:@selector(buttonClicked:) forControlEvents:UIControlEventTouchUpInside];
    [buttonTwo addTarget:self action:@selector(buttonClicked:) forControlEvents:UIControlEventTouchUpInside];
    [buttonThree addTarget:self action:@selector(buttonClicked:) forControlEvents:UIControlEventTouchUpInside];
    [buttonFour addTarget:self action:@selector(buttonClicked:) forControlEvents:UIControlEventTouchUpInside];
    [buttonFive addTarget:self action:@selector(buttonClicked:) forControlEvents:UIControlEventTouchUpInside];

//    self.tabBarController.tabBar.layer.borderWidth = 2;
//    self.tabBarController.tabBar.layer.borderColor = [UIColor blueColor].CGColor;
    
    // Add my new buttons to the view
    [self.view addSubview:buttonOne];
    [self.view addSubview:buttonTwo];
    [self.view addSubview:buttonThree];
    [self.view addSubview:buttonFour];
    [self.view addSubview:buttonFive];
    [self.view addSubview:labelNoti];
    [self.view addSubview:labelProfile];
    [self selectTab:0];

    //Call App agreement if first time install it show otherwise skip
    [theApp addingWebSubView];
}

-(void)clearCountsLbl{
    dispatch_async(dispatch_get_main_queue(), ^{
        labelProfile.backgroundColor = [UIColor clearColor];
        labelProfile.text =@"";
    });
}

#pragma mark   WSDL DelegateMethod

//proxy finished, (id)data is the object of the relevant method service
-(void)proxyRecievedError:(NSException*)ex InMethod:(NSString*)method
{
    
    NSLog(@"Exeption in service %@",method);
    @try
    {
        
    }
    @catch (NSException * e)
    {
        NSLog(@"Exception: %@", e);
    }
    
}

//proxy finished, (id)data is the object of the relevant method service
-(void)proxydidFinishLoadingData:(id)data InMethod:(NSString*)method
{
    
    NSLog(@"Service %@ Done!",method);
    
    NSMutableDictionary * defaultDict = [[NSMutableDictionary alloc]init];
    
    [defaultDict addEntriesFromDictionary:[NSJSONSerialization JSONObjectWithData:[data dataUsingEncoding:NSUTF8StringEncoding] options:0 error:nil]];
    
    [theApp.countDetailDict removeAllObjects];
    [theApp.countDetailDict addEntriesFromDictionary:defaultDict];
    
    
    NSLog(@"Message Page Array :%@",defaultDict);
    
    
    NSString *strError = [NSString stringWithFormat:@"%@",[defaultDict objectForKey:@"status"]];
    
    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]==NULL)
    {
        //labelNoti.hidden = NO;
        labelNoti.text = @"";
        [labelNoti setFont:[UIFont fontWithName:@"Arial Rounded MT Bold" size:18]];
    }
    else
    {
        
        if([strError isEqualToString:@"true"])
        {
            NSString *chatCount = [NSString stringWithFormat:@"%@",[[defaultDict objectForKey:@"result"]objectForKey:@"chatCount"]];
            NSString *notificationCount = [NSString stringWithFormat:@"%@",[[defaultDict objectForKey:@"result"]objectForKey:@"notificationCount"]];

            
            if ([chatCount isEqualToString:@"0"])
            {
                labelNoti.backgroundColor = [UIColor clearColor];
                labelNoti.text =@"";
            }
            else
            {
                // labelNoti.hidden = NO;
                
                labelNoti.backgroundColor = AppThemeColor;

                labelNoti.text = chatCount;

                
                [labelNoti setFont:[UIFont fontWithName:appFontBold size:12]];
                
                
            }
            
            if ([notificationCount isEqualToString:@"0"])
            {
                labelProfile.backgroundColor = [UIColor clearColor];
                labelProfile.text =@"";
            }
            else
            {
                // labelNoti.hidden = NO;
                
                labelProfile.backgroundColor = AppThemeColor;
                
                labelProfile.text = notificationCount;
                
                [labelProfile setFont:[UIFont fontWithName:appFontBold size:12]];
                
                
                
                
            }

        }else if([strError isEqualToString:@"error"]){
            [HSUtility adminDisable];
        }
    }
   
    
}


#pragma mark tabbar action

- (void)buttonClicked:(id)sender
{
    
    theApp.notificationredirectionFlag = NO;
    [theApp.imageCapturedArray removeAllObjects];
    [theApp.selectedImageArray removeAllObjects];
    [theApp.tabViewControllerObj.tabBarController showNewTabBar];
    
    {
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@getcountdetails",restSiteURL];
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
                [theApp.countDetailDict removeAllObjects];
                [theApp.countDetailDict addEntriesFromDictionary:responseDictionary];
                
                
                //NSLog(@"Message Page Array :%@",defaultDict);
                
                
                NSString *strError = [NSString stringWithFormat:@"%@",[responseDictionary objectForKey:@"status"]];
                
                if ([[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]==NULL)
                {
                    //labelNoti.hidden = NO;
                    dispatch_async(dispatch_get_main_queue(), ^{
                        labelNoti.text = @"";
                        [labelNoti setFont:[UIFont fontWithName:@"Arial Rounded MT Bold" size:18]];
                    });
                }
                else
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                    
                    if([strError isEqualToString:@"true"])
                    {
                        NSString *chatCount = [NSString stringWithFormat:@"%@",[[responseDictionary objectForKey:@"result"]objectForKey:@"chatCount"]];
                        NSString *notificationCount = [NSString stringWithFormat:@"%@",[[responseDictionary objectForKey:@"result"]objectForKey:@"notificationCount"]];
                        
                        if ([chatCount isEqualToString:@"0"])
                        {
                            labelNoti.backgroundColor = [UIColor clearColor];
                            labelNoti.text =@"";
                        }
                        else
                        {
                            // labelNoti.hidden = NO;
                            
                            labelNoti.backgroundColor = AppThemeColor;
                            
                            labelNoti.text = chatCount;
                            
                            
                            [labelNoti setFont:[UIFont fontWithName:appFontBold size:12]];
                            
                            
                        }
                        
                        if ([notificationCount isEqualToString:@"0"])
                        {
                            dispatch_async(dispatch_get_main_queue(), ^{
                            self.labelProfile.backgroundColor = [UIColor clearColor];
                            self.labelProfile.text =@"";
                            });
                        }
                        else
                        {
                            // labelNoti.hidden = NO;
                            labelProfile.backgroundColor = AppThemeColor;
                            labelProfile.text = notificationCount;
                            [labelProfile setFont:[UIFont fontWithName:appFontBold size:12]];
                        }
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }
                    });
                }
            }
        }];
        [dataTask resume];
    }

    if ([theApp connectedToNetwork])
    {
        int tagNum = (int)[sender tag];
        if (tagNum!=2 && tagNum!=3 && tagNum!=4)
        {
            theApp.tabID = tagNum;
            [self selectTab:tagNum];
        }
        else
        {
            if ([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]==NULL)
            {
                [self goToWelcomePage];
            }
            else if(tagNum==2)
            {
                theApp.editFlag = NO;
                theApp.editImageFlag=NO;
                [theApp.addProductPhotos removeAllObjects];
                UINavigationController * vc = [theApp.tabViewControllerObj.tabBarController.viewControllers objectAtIndex:theApp.tabID];
                theApp.tabPostFrom = @"custom";
                NSLog(@"called custom tab ");

                @try {
                    [vc pushViewController:self.imagePicker animated:NO];
                } @catch (NSException * ex) {
                    //“Pushing the same view controller instance more than once is not supported”
                    //NSInvalidArgumentException
                    NSLog(@"Exception: [%@]:%@",[ex  class], ex );
                    NSLog(@"ex.name:'%@'", ex.name);
                    NSLog(@"ex.reason:'%@'", ex.reason);
                    //Full error includes class pointer address so only care if it starts with this error
                    NSRange range = [ex.reason rangeOfString:@"Pushing the same view controller instance more than once is not supported"];
                    
                    if ([ex.name isEqualToString:@"NSInvalidArgumentException"] &&
                        range.location != NSNotFound) {
                        //view controller already exists in the stack - just pop back to it
                        [vc popToViewController:self.imagePicker animated:NO];
                    } else {
                        NSLog(@"ERROR:UNHANDLED EXCEPTION TYPE:%@", ex);
                    }
                } @finally {
                    //NSLog(@"finally");
                }
                
            }
            else
            {
                theApp.tabID = tagNum;
                [self selectTab:tagNum];
            }
        }
    }
    else
    {
        [theApp networkError];
    }
}

- (void)selectTab:(int)tabID
{
    [buttonOne setImage:[UIImage imageNamed:@"tab_home.png"] forState:UIControlStateNormal];
    [buttonTwo setImage:[UIImage imageNamed:@"tab_category.png"] forState:UIControlStateNormal];
    [buttonThree setImage:[UIImage imageNamed:@"tab_camera.png"] forState:UIControlStateNormal];
    [buttonFour setImage:[UIImage imageNamed:@"tab_messages.png"] forState:UIControlStateNormal];
    [buttonFive setImage:[UIImage imageNamed:@"tab_profile.png.png"] forState:UIControlStateNormal];
    
    switch(tabID)
    {
        case 0:
        {
            [theApp.tabViewControllerObj poptoHomeNavi];
            [buttonOne setImage:[UIImage imageNamed:@"tab_home_sel.png"] forState:UIControlStateNormal];
            break;
        }
        case 1:
        {
            [buttonTwo setImage:[UIImage imageNamed:@"tab_category_sel.png"] forState:UIControlStateNormal];
//            if([theApp.CategoryTabbed isEqualToString:@"Category"])
//            {
//                [theApp.tabViewControllerObj poptoCategoryNavi];
//            }else{
//                [self goToCatResultPage];
//            }
            [theApp.tabViewControllerObj poptoCategoryNavi];

            break;
        }
        case 2:
        {
            if ([[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]==NULL)
            {
                [self goToWelcomePage];
            }
            else
            {
                [buttonThree setImage:[UIImage imageNamed:@"tab_camera_sel.png"] forState:UIControlStateNormal];
            }
            break;
        }
        case 3:
        {
            if ([[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]==NULL)
            {
                [self goToWelcomePage];
            }
            else
            {
                [buttonFour setImage:[UIImage imageNamed:@"tab_messages_sel.png"] forState:UIControlStateNormal];
                [theApp.tabViewControllerObj poptoMessageNavi];
            }
            break;
        }
        case 4:
        {
            if ([[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]==NULL)
            {
                [self goToWelcomePage];
            }
            else
            {
                
                [theApp.tabViewControllerObj poptoProfileNavi];
                [buttonFive setImage:[UIImage imageNamed:@"tab_profile_sel.png"] forState:UIControlStateNormal];
            }
            break;
        }
    }
    self.selectedIndex = tabID;
}


#pragma mark Redirect to Welcome Page
-(void) goToWelcomePage
{
    [self selectTab:0];
    welcomeScreen*firstpageObj=[[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
    [firstpageObj setModalPresentationStyle:UIModalPresentationFullScreen];

  [self.view.window.rootViewController presentViewController:firstpageObj animated:YES completion:nil];
    
}


#pragma mark - Dealloc


- (void)dealloc {
    [buttonOne release];
    [buttonTwo release];
    [buttonThree release];
    [buttonFour release];
    [buttonFive release];
    [footerBackG release];
    [labelNoti release];
    [labelProfile release];

    [super dealloc];
}



@end
