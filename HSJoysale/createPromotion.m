//
//  createPromotion.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 27/06/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

/*
 * Login user's product can promote by two types urgent and advertisement
 * Using cards, paypal account, This page call from itemDetail page, post product also.
 */

#import "createPromotion.h"
#import "ProfileDetailPage.h"
#import "ThawaniPaymentPage.h"

@interface createPromotion ()
{
    //For Brain tree
    NSMutableArray *tokenArray;
}

@end

@implementation createPromotion

- (void)viewDidLoad
{
    //Initialization
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    
    //Appearance
    
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.navigationController setNavigationBarHidden:NO];

    
    statusBarView = [UIView new];
    [statusBarView setFrame:CGRectMake(0, -64, delegate.windowWidth, 20)];
    if(is_iPhoneX)
    {
        [statusBarView setFrame:CGRectMake(0, -145, delegate.windowWidth, 44)];
        
    }
    [statusBarView setBackgroundColor:AppThemeColor];
    [self.view addSubview:statusBarView];
    //Properties
    
    [MainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-64)];
    [ButtonView setFrame:CGRectMake(0, 0, delegate.windowWidth, 50)];
    [UrgentTableview setFrame:CGRectMake(0, 55, delegate.windowWidth, delegate.windowHeight-177)];
   
    if (is_iPhoneX) {
        [AdvertisementTableview setFrame:CGRectMake(0, 55, delegate.windowWidth, delegate.windowHeight-210)];
    }else{
        [AdvertisementTableview setFrame:CGRectMake(0, 55, delegate.windowWidth, delegate.windowHeight-177)];
    }

    
    [UrgentTableview setBackgroundColor:BackGroundColor];
    [AdvertisementTableview setBackgroundColor:BackGroundColor];
    [UrgentTableview setTag:100];
    [AdvertisementTableview setTag:101];
    [AdvertisementTableview setHidden:YES];
    [UrgentTableview reloadData];
    
    [UrgentBtn setFrame:CGRectMake(0, 0, delegate.windowWidth/2, 50)];
    UrgentBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentCenter;
    UrgentBtn.contentEdgeInsets = UIEdgeInsetsMake(0, 0, 0, 20);
    UrgentBtn.titleLabel.font = [UIFont fontWithName:appFontRegular size:17];
    [UrgentBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
    [AdvBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
    [UrgentBtn setTitle:[delegate.languageDict objectForKey:@"urgent"] forState:UIControlStateNormal];

    [AdvBtn setFrame:CGRectMake(delegate.windowWidth/2, 0, delegate.windowWidth/2, 50)];
    AdvBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentCenter;
    AdvBtn.contentEdgeInsets = UIEdgeInsetsMake(0, 10, 0, 0);
    AdvBtn.titleLabel.font = [UIFont fontWithName:appFontRegular size:17];
    [UrgentBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
    [AdvBtn setTitle:[delegate.languageDict objectForKey:@"advertisement"] forState:UIControlStateNormal];
    
    [promoteBtn setTitle:[delegate.languageDict objectForKey:@"pay_and_highlight"] forState:UIControlStateNormal];
    promoteBtn.layer.cornerRadius=2;
    promoteBtn.layer.masksToBounds=YES;
    [PromoteView setHidden:YES];
    if (is_iPhoneX) {
        PromoteView.frame = CGRectMake(0, delegate.windowHeight-160, delegate.windowWidth, 80);
        promoteBtn.frame =  CGRectMake(10, 10, delegate.windowWidth-20, 40);

        [MainView addSubview:PromoteView];
    }
    [promoteBtn setBackgroundColor:AppThemeColor];
    [promoteBtn.titleLabel setFont:ButtonFont];

    //Functionalties
    
    selectedPlan=-1;
    paymentFlag = NO;
    
    //FunctionCall
    [self loadingIndicator];
    [self barButtonFunction];

    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    [self loadingUserAddedData];
    }
    [super viewDidLoad];
}
#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
- (UIStatusBarStyle)preferredStatusBarStyle
{
    
    return UIStatusBarStyleDefault;
}
-(void)viewWillAppear:(BOOL)animated{
    
    if ([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
        self.navigationController.interactivePopGestureRecognizer.enabled = NO;
    }

    
    [self setNeedsStatusBarAppearanceUpdate];

    if([promoteArray count]>0){
        [PromoteView setHidden:NO];
    }else{
        [PromoteView setHidden:YES];
    }
    if(paymentFlag){
        //[self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    }
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.navigationController setNavigationBarHidden:NO];

}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    
    if ([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
        self.navigationController.interactivePopGestureRecognizer.enabled = YES;
    }
}

#pragma mark - Navigation Items

-(void) barButtonFunction
{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:whitecolor];
    
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    CALayer *bottomBorder = [CALayer layer];

       bottomBorder.frame = CGRectMake(-10.0f, 43.0f, leftNaviNaviButtonView.frame.size.width, 1.0f);

       bottomBorder.backgroundColor = navbor.CGColor;
         [leftNaviNaviButtonView.layer addSublayer:bottomBorder];
    if (isAboveiOSVersion7)
    {
        negativeSpacer.width = -20;
    }
    else
    {
        negativeSpacer.width = -10;
    }
    
    backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:clearcolor];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateNormal];
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateHighlighted];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    UILabel * PromotionTitle = [[[UILabel alloc]init]autorelease];
    [PromotionTitle setText:[delegate.languageDict objectForKey:@"create_promotion"]];
    [PromotionTitle setTextColor:BlackTextColor];
    [PromotionTitle setBackgroundColor:clearcolor];
    [PromotionTitle setFont:[UIFont fontWithName:appFontRegular size:20]];
    [PromotionTitle setFrame:CGRectMake(50+[HSUtility adjustablePadding],5,delegate.windowWidth-100,34)];
    [PromotionTitle setTextAlignment:NSTextAlignmentCenter];
    [leftNaviNaviButtonView addSubview:PromotionTitle];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}
#pragma  mark -  Back Button Action Performed

-(void) backBtnClicked
{
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.navigationController setNavigationBarHidden:YES];
    if([delegate.fromAddproduct isEqualToString:@"YES"]){
        delegate.fromAddproduct = @"NO";
        [self.navigationController popToRootViewControllerAnimated:YES];
    }else{
        [self.navigationController popViewControllerAnimated:YES];
    }
}

#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:AppThemeColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth/2)-15, (delegate.windowHeight-150)/2, 30, 30)];
    [_multiColorLoader startAnimation];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view addSubview:_multiColorLoader];
    [self.view bringSubviewToFront:_multiColorLoader];
}

-(void) startLoadig
{
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
}

-(void) stopLoading
{
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
}

#pragma mark - product HeaderValue (for navigationbar)

-(void)loadproductHeaderValues:(NSMutableArray*)productDetailarray;
{
    productDetailArray = [[NSMutableArray alloc] init];
    [productDetailArray addObjectsFromArray:productDetailarray];
}

#pragma mark - Payment Button tapped

- (void)promoteBtnTapped:(id)sender
{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
        NSString * message=@"";
        NSString * amount=@"";
        if (UrgentTableview.hidden == NO)
        {
            if([promoteArray count]>0){
                message=@"";
                amount = [NSString stringWithFormat:@"%@ %.2f",[[promoteArray objectAtIndex:0] objectForKey:@"currency_symbol"],[[[promoteArray objectAtIndex:0] objectForKey:@"urgent"] doubleValue]];
            }else{
                message=@"Please try after some minute!";
            }
        }
        else
        {
            if (selectedPlan < 0) {
                message=@"Please select the Promotion, you like to pay for";
            }else{
                amount = [NSString stringWithFormat:@"%@ %.2f",[[promoteArray objectAtIndex:0] objectForKey:@"currency_symbol"],[[[[[promoteArray objectAtIndex:0] objectForKey:@"other_promotions"] objectAtIndex:selectedPlan] objectForKey:@"price"] doubleValue]];
                [[NSUserDefaults standardUserDefaults] setObject:[[promoteArray objectAtIndex:0] objectForKey:@"currency_symbol"] forKey:@"currencysymbol"];
                [[NSUserDefaults standardUserDefaults] setObject:amount forKey:@"selectplan"];
                
            }
        }
        if(![message isEqualToString: @""]){
            
            
            UIAlertController * alert = [UIAlertController
                                         alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                         message:message
                                         preferredStyle:UIAlertControllerStyleAlert];
            
       
            
            UIAlertAction* noButton = [UIAlertAction
                                       actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                       style:UIAlertActionStyleDefault
                                       handler:^(UIAlertAction * action) {
                                           //Handle no, thanks button
                                       }];
            
            [alert addAction:noButton];
            
            [self presentViewController:alert animated:YES completion:nil];
          
            
        }else
            
        {
            [self postNonceToServer];
            
//            if(paymentFlag){
//
//            }else{
//                [self stopLoading];
//
//                [backBtn setEnabled:YES];
//            // Create a BTDropInViewController
//                NSLog(@"%@",self.braintreeClient);
//                BTDropInRequest *request = [[BTDropInRequest alloc] init];
//                BTDropInController *dropIn = [[BTDropInController alloc] initWithAuthorization:self.braintreeClient request:request handler:^(BTDropInController * _Nonnull controller, BTDropInResult * _Nullable result, NSError * _Nullable error)
//                                              {
//
//
//                                                  if (error != nil) {
//                                                      [self stopLoading];
//                                                      [backBtn setEnabled:YES];
//                                                  }
//                                                  else if (result.cancelled)
//                                                  {
//
//                                                      [self stopLoading];
//                                                      [backBtn setEnabled:YES];[self.tabBarController.tabBar setHidden:YES];
//                                                      [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
//                                                      [self.navigationController setNavigationBarHidden:NO];
//                                                      [self dismissViewControllerAnimated:YES completion:nil];
//                                                  } else
//                                                  {
//
//                                                      paymentFlag = YES;
//                                                      [self dismissViewControllerAnimated:YES completion:nil];
//                                                      [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
//                                                      [self postNonceToServer:result.paymentMethod.nonce];
//                                                      // request.applePayDisabled = NO;
//                                                      // Use the BTDropInResult properties to update your UI
//                                                      // result.paymentOptionType
//                                                      // result.paymentMethod
//                                                      // result.paymentIcon
//                                                      // result.paymentDescription
//                                                  }
//                                              }];
//                [self presentViewController:dropIn animated:YES completion:nil];
//
//
//
////            UINavigationController * vc = [delegate.tabViewControllerObj.tabBarController.viewControllers objectAtIndex:delegate.tabID];
////                vc.navigationItem.leftBarButtonItem.tintColor = [UIColor whiteColor];
////
////
////            [vc pushViewController:dropIn animated:YES];
//            }
       }
    }
}

#pragma mark payment Cancel

- (void)userDidCancelPayment
{
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.navigationController setNavigationBarHidden:NO];
    [self.navigationController popViewControllerAnimated:YES];
    [self stopLoading];
    [backBtn setEnabled:YES];
}

//- (void)dropInViewControllerDidCancel:(__unused BTDropInViewController *)viewController {
//    [delegate.tabViewControllerObj.tabBarController dismissViewControllerAnimated:YES completion:nil];
//}
//
//#pragma mark payment Success
//
//- (void)dropInViewController:(BTDropInViewController *)viewController
//  didSucceedWithTokenization:(BTPaymentMethodNonce *)paymentMethodNonce {
//    // Send payment method nonce to your server for processing
//    paymentFlag = YES;
//    [self.navigationController popViewControllerAnimated:YES];
//    [self postNonceToServer:paymentMethodNonce.nonce];
//    //[self dismissViewControllerAnimated:YES completion:nil];
//
//}

- (void)postNonceToServer{
    

    
    {
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@promotionkevinpayment",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate ;
        NSString *currenctData = [[promoteArray objectAtIndex:0] objectForKey:@"currency_code"];
        NSString *curreny_str = [currenctData stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
        if (UrgentTableview.hidden == NO)
        {
            userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&item_id=%@&promotion_id=0&currency_code=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[productDetailArray objectAtIndex:0],curreny_str];
        }
        else
        {
            userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&item_id=%@&promotion_id=%@&currency_code=%@&",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[productDetailArray objectAtIndex:0],[[[[promoteArray objectAtIndex:0] objectForKey:@"other_promotions"] objectAtIndex:selectedPlan] objectForKey:@"id"],curreny_str];
        }
        NSLog(@"\n🔹 API URL: %@\n🔹 POST Params: %@", urlString, userUpdate);
        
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
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [self performSelectorInBackground:@selector(stopLoading) withObject:nil];
                        [self stopLoading];
                    ThawaniPaymentPage *paymentViewController = [[ThawaniPaymentPage alloc]
                                                                 initWithNibName:@"ThawaniPaymentPage" bundle:nil];
                        
                        paymentViewController.promote = [productDetailArray objectAtIndex:0];
                      
                        
                        if (UrgentTableview.hidden == NO)
                        {
//                            paymentViewController.prodctpromote = [[NSMutableArray alloc] initWithObjects:@"0", nil] ;
                            [paymentViewController PromotionData:@"0"];
                        }else{
//                        paymentViewController.prodctpromote = [[[[promoteArray objectAtIndex:0] objectForKey:@"other_promotions"] objectAtIndex:selectedPlan] objectForKey:@"id"];
                            [paymentViewController PromotionData:[NSString stringWithFormat:@"%@",[[[[promoteArray objectAtIndex:0] objectForKey:@"other_promotions"] objectAtIndex:selectedPlan] objectForKey:@"id"]]];

                        }
                        
                        
                    paymentViewController.urlContent = [responseDictionary objectForKey:@"url"];
                    [self.navigationController pushViewController:paymentViewController animated:false];
                   });
                    
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                }else{
                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                }
            }
        }];
        [dataTask resume];
    }
}

#pragma mark - Load client token for braintree

-(void)loadingClientToken
{
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@braintreeClientToken",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *foo = [[promoteArray objectAtIndex:0] objectForKey:@"currency_code"];
        NSString *trimmed = [foo stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&currency_code=%@",restAuth,trimmed];
        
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
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                    self.braintreeClient = [responseDictionary objectForKey:@"token"];
                    [promoteBtn addTarget:self action:@selector(promoteBtnTapped:) forControlEvents:UIControlEventTouchUpInside];
                    });
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
            }
        }];
        [dataTask resume];
}

#pragma mark - Load Promotion payment amount Details

-(void)loadingUserAddedData
{
    //[backBtn setEnabled:NO];
    
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@getpromotion",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@",restAuth];
        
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
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        promoteArray = [[NSMutableArray alloc] init];
                        [promoteArray addObject:[responseDictionary objectForKey:@"result"]];
                      //  [self loadingClientToken];
                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                        if([promoteArray count]>0){
                            [PromoteView setHidden:NO];
                            [UrgentTableview reloadData];
                        }else{
                            [PromoteView setHidden:YES];
                        }
                    });
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
            }
        }];
        [dataTask resume];
    [self stopLoading];
}

#pragma mark - TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    if(tableView.tag==100){
        return 3;
    }else{
        return 4;
    }
    return 1;
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(tableView.tag==100){
        if(indexPath.section==0){
            NSString *Description = [delegate.languageDict objectForKey:@"urgent_ads_highlighted"];
            
            NSString *Price = [NSString stringWithFormat:@"%@ %.2f",[[promoteArray objectAtIndex:0] objectForKey:@"currency_symbol"],[[[promoteArray objectAtIndex:0] objectForKey:@"urgent"] doubleValue]];
            //@"$5.00";
            
            NSString *text = [NSString stringWithFormat:@"%@%@",Description,Price];
            
            CGRect textRect = [text boundingRectWithSize: CGSizeMake( delegate.windowWidth-40, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontRegular size:18]} context:nil];
            return textRect.size.height+50;
        }else if(indexPath.section==1)
        {
            NSString * text=@"";
            CGRect textRect;
            if(indexPath.row==0)
            {
                text =[delegate.languageDict objectForKey:@"urgent_tag_features"];
                textRect = [text boundingRectWithSize: CGSizeMake(delegate.windowWidth-50, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontBold size:18]} context:nil];
            }
            else{
              
                textRect = [text boundingRectWithSize: CGSizeMake(delegate.windowWidth-60, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontRegular size:14]} context:nil];

                if(indexPath.row==1){
                    text =[delegate.languageDict objectForKey:@"urgent_feature_list1"];
                }else if(indexPath.row==2){
                    text =[delegate.languageDict objectForKey:@"urgent_feature_list2"];
                }else if(indexPath.row==3){
                    text =[delegate.languageDict objectForKey:@"urgent_feature_list3"];
                }else if(indexPath.row==4){
                    text =[delegate.languageDict objectForKey:@"urgent_feature_list4"];
                }
            }

            return textRect.size.height+20;
            
        }else{
            return 220;
        }
    }
    else{
        if(indexPath.section==0){
            NSString *Description = [delegate.languageDict objectForKey:@"ads_instant_viewable"];
            
            NSString *Price = @"";
            
            NSString *text = [NSString stringWithFormat:@"%@%@",Description,Price];
            
            CGRect textRect = [text boundingRectWithSize: CGSizeMake( delegate.windowWidth-40, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontRegular size:18]} context:nil];
            return textRect.size.height+50;        }
        else if(indexPath.section==2)
        {
            NSString * text=@"";
            CGRect textRect;
            if(indexPath.row==0)
            {
                text =[delegate.languageDict objectForKey:@"promote_tag_features"];
                textRect = [text boundingRectWithSize: CGSizeMake(delegate.windowWidth-50, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontBold size:18]} context:nil];
            }
            else{
                
                textRect = [text boundingRectWithSize: CGSizeMake(delegate.windowWidth-60, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontRegular size:14]} context:nil];
                
                if(indexPath.row==1){
                    text =[delegate.languageDict objectForKey:@"promote_feature_list1"];
                }else if(indexPath.row==2){
                    text =[delegate.languageDict objectForKey:@"promote_feature_list2"];
                }else if(indexPath.row==3){
                    text =[delegate.languageDict objectForKey:@"promote_feature_list3"];
                }else if(indexPath.row==4){
                    text =[delegate.languageDict objectForKey:@"promote_feature_list4"];
                }
            }
            
            return textRect.size.height+20;
            
        }
        else if(indexPath.section==1){
            return 71;
        }
        else{
            return 220;
        }
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if(tableView.tag==100){
        if([promoteArray count]>0){
            if(section==1){
                return 5;
            }else{
                return 1;
            }

        }else{
            return 0;
        }
    }else{
        if(section==0 || section ==3){
            return 1;
        }if(section==2){
            return 5;
        }else{
            return [[[promoteArray objectAtIndex:0] objectForKey:@"other_promotions"] count];
        }
    }
    return 30;
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *cellIdentifier = @"cellIdentifier";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    
    if (cell == nil)
    {
        cell = [[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
                                       reuseIdentifier:cellIdentifier] autorelease];
    }
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];

    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    if(tableView.tag==100)
    {
        
        UIView * contentView = [[[UIView alloc] init] autorelease];
        [contentView setBackgroundColor:clearcolor];
        
        if(indexPath.section==0){
            [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 90)];
            
            NSString *Description = [delegate.languageDict objectForKey:@"urgent_ads_highlighted"];
            
            NSString *Price = [NSString stringWithFormat:@"%@ %.2f",[[promoteArray objectAtIndex:0] objectForKey:@"currency_symbol"],[[[promoteArray objectAtIndex:0] objectForKey:@"urgent"] doubleValue]];
            //@"$5.00";
            
            NSString *text = [NSString stringWithFormat:@"%@%@",Description,Price];
           
            
            CGRect textRect = [text boundingRectWithSize: CGSizeMake( delegate.windowWidth-40, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontBold size:18]} context:nil];
            
            // Define general attributes for the entire text
            NSDictionary *attribs = @{
                                      NSForegroundColorAttributeName:headercolor,
                                      NSFontAttributeName: [UIFont fontWithName:appFontRegular size:18.0]
                                      };
            NSMutableAttributedString *attributedText = [[NSMutableAttributedString alloc] initWithString:text attributes:attribs];
            
            NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
            [paragraphStyle setLineSpacing:3.5];
            [paragraphStyle setAlignment:NSTextAlignmentCenter];
            
            UIFont *boldFont = [UIFont fontWithName:appFontRegular size:15.0];
            NSRange range = [text rangeOfString:Price];
            [attributedText setAttributes:@{NSForegroundColorAttributeName: AppThemeColor,
                                            NSFontAttributeName:boldFont} range:range];
            
            [attributedText addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, [text length])];

            UILabel * DescriptionLabel = [[[UILabel alloc] init] autorelease];
            [DescriptionLabel setBackgroundColor:clearcolor];
            DescriptionLabel.numberOfLines=0;
            DescriptionLabel.lineBreakMode=NSLineBreakByWordWrapping;
            [DescriptionLabel setTextAlignment:NSTextAlignmentCenter];
            [DescriptionLabel setTextColor:headercolor];
            [DescriptionLabel setFrame:CGRectMake(20, 0, delegate.windowWidth-40, textRect.size.height+40)];
            [contentView addSubview:DescriptionLabel];
            DescriptionLabel.attributedText = attributedText;
        }else if(indexPath.section==1){
            
            if(indexPath.row==0)
            {
                UILabel * DescriptionLabel = [[[UILabel alloc] init] autorelease];
                [DescriptionLabel setBackgroundColor:clearcolor];
                DescriptionLabel.numberOfLines=0;
                DescriptionLabel.lineBreakMode=NSLineBreakByWordWrapping;
                [DescriptionLabel setTextAlignment:NSTextAlignmentCenter];
                [DescriptionLabel setTextColor:headercolor];
                [DescriptionLabel setFont:[UIFont fontWithName:appFontBold size:18]];
                CGRect textRect = [[delegate.languageDict objectForKey:@"urgent_tag_features"] boundingRectWithSize: CGSizeMake(delegate.windowWidth-50, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontBold size:18]} context:nil];
                [DescriptionLabel setFrame:CGRectMake(30, 0, delegate.windowWidth-50, textRect.size.height)];

                [DescriptionLabel setText:[delegate.languageDict objectForKey:@"urgent_tag_features"]];
                [contentView addSubview:DescriptionLabel];
                
            }
            else{
                UIImageView *mobileImgView = [[[UIImageView alloc] init] autorelease];
                [mobileImgView setImage:[UIImage imageNamed:@"tick-green.png"]];
                [mobileImgView setBackgroundColor:clearcolor];
                [mobileImgView setContentMode:UIViewContentModeScaleAspectFit];
                [mobileImgView setFrame:CGRectMake(30, 10, 10, 10)];
                [contentView addSubview:mobileImgView];
                NSString * text=@"";
                if(indexPath.row==1){
                    text =[delegate.languageDict objectForKey:@"urgent_feature_list1"];
                }else if(indexPath.row==2){
                    text =[delegate.languageDict objectForKey:@"urgent_feature_list2"];
                }else if(indexPath.row==3){
                    text =[delegate.languageDict objectForKey:@"urgent_feature_list3"];
                }else if(indexPath.row==4){
                    text =[delegate.languageDict objectForKey:@"urgent_feature_list4"];
                }

                
                CGRect textRect = [text boundingRectWithSize: CGSizeMake(delegate.windowWidth-60, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontRegular size:14]} context:nil];

                UILabel * DescriptionLabel = [[[UILabel alloc] init] autorelease];
                [DescriptionLabel setBackgroundColor:clearcolor];
                DescriptionLabel.numberOfLines=0;
                DescriptionLabel.lineBreakMode=NSLineBreakByWordWrapping;
                [DescriptionLabel setTextAlignment:NSTextAlignmentCenter];
                [DescriptionLabel setTextColor:headercolor];
                [DescriptionLabel setFrame:CGRectMake(50, 5, delegate.windowWidth-60, textRect.size.height+5)];
                [DescriptionLabel setText:text];
                [DescriptionLabel setFont:[UIFont fontWithName:appFontRegular size:14]];
                [DescriptionLabel setTextAlignment:NSTextAlignmentLeft];
                [contentView addSubview:DescriptionLabel];
            }
            
            
        }
        else{
            [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 490)];
            contentView.layer.masksToBounds=YES;
            UIImageView *mobileImgView = [[[UIImageView alloc] init] autorelease];
            [mobileImgView setImage:[UIImage imageNamed:@"promote_urgent.png"]];
            [mobileImgView setBackgroundColor:clearcolor];
            [mobileImgView setContentMode:UIViewContentModeScaleAspectFit];
            [mobileImgView setFrame:CGRectMake(20, 0, delegate.windowWidth-40, 220)];
            [contentView addSubview:mobileImgView];
            
            
            
            
            UILabel * productType = [[[UILabel alloc] init] autorelease];
            [productType setFont:[UIFont fontWithName:appFontRegular size:12]];
            [productType setTextColor:whitecolor];
            [productType setTextAlignment:NSTextAlignmentCenter];
            productType.layer.cornerRadius=2;
            productType.layer.masksToBounds=YES;
            productType.numberOfLines=2;
            [productType setText:[NSString stringWithFormat:@"\n%@",[delegate.languageDict objectForKey:@"urgent"]]];
            [productType setBackgroundColor:redcolor];
            [productType setFrame:CGRectMake(mobileImgView.frame.size.width-productType.intrinsicContentSize.width-40, 87, productType.intrinsicContentSize.width+10, 30)];
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [productType setFrame:CGRectMake(50, 87, productType.intrinsicContentSize.width+10, 30)];
            }
          
//            [contentView addSubview:productType];

            
        }
        [cell.contentView setBackgroundColor:BackGroundColor];
        [cell.contentView addSubview:contentView];
        
    }else{
        UIView * contentView = [[[UIView alloc] init] autorelease];
        [contentView setBackgroundColor:clearcolor];
        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 90)];
        if(indexPath.section==0){
            [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 90)];
            NSString *Description = [delegate.languageDict objectForKey:@"ads_instant_viewable"];
            
            NSString *Price = @"";
            
            NSString *text = [NSString stringWithFormat:@"%@%@",Description,Price];
            
            CGRect textRect = [text boundingRectWithSize: CGSizeMake( delegate.windowWidth-40, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontRegular size:18]} context:nil];

            
            // Define general attributes for the entire text
            NSDictionary *attribs = @{
                                      NSForegroundColorAttributeName:headercolor,
                                      NSFontAttributeName: [UIFont fontWithName:appFontRegular size:18]
                                      };
            NSMutableAttributedString *attributedText = [[NSMutableAttributedString alloc] initWithString:text attributes:attribs];
            

            
            UIFont *boldFont = [UIFont fontWithName:appFontRegular size:18.0];
            NSRange range = [text rangeOfString:Price];
            [attributedText setAttributes:@{NSForegroundColorAttributeName: AppThemeColor,
                                            NSFontAttributeName:boldFont} range:range];
            
            NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
            [paragraphStyle setLineSpacing:3.5];
            [attributedText addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, [text length])];

            
            UILabel * DescriptionLabel = [[[UILabel alloc] init] autorelease];
            [DescriptionLabel setBackgroundColor:clearcolor];
            DescriptionLabel.numberOfLines=0;
            DescriptionLabel.lineBreakMode=NSLineBreakByWordWrapping;
            [DescriptionLabel setTextAlignment:NSTextAlignmentCenter];
            [DescriptionLabel setTextColor:headercolor];
            [DescriptionLabel setFrame:CGRectMake(20, 0, delegate.windowWidth-40, textRect.size.height+50)];
            [contentView addSubview:DescriptionLabel];
            DescriptionLabel.attributedText = attributedText;
        }else if(indexPath.section==2)
        {
            
            if(indexPath.row==0)
            {
                UILabel * DescriptionLabel = [[[UILabel alloc] init] autorelease];
                [DescriptionLabel setBackgroundColor:clearcolor];
                DescriptionLabel.numberOfLines=0;
                DescriptionLabel.lineBreakMode=NSLineBreakByWordWrapping;
                [DescriptionLabel setTextAlignment:NSTextAlignmentCenter];
                [DescriptionLabel setTextColor:headercolor];
                [DescriptionLabel setFont:[UIFont fontWithName:appFontBold size:18]];
                CGRect textRect = [[delegate.languageDict objectForKey:@"promote_tag_features"] boundingRectWithSize: CGSizeMake(delegate.windowWidth-50, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontBold size:18]} context:nil];
                [DescriptionLabel setFrame:CGRectMake(30, 10, delegate.windowWidth-50, textRect.size.height)];
                
                [DescriptionLabel setText:[delegate.languageDict objectForKey:@"promote_tag_features"]];
                [contentView addSubview:DescriptionLabel];
                
            }
            else{
                UIImageView *mobileImgView = [[[UIImageView alloc] init] autorelease];
                [mobileImgView setImage:[UIImage imageNamed:@"tick-green.png"]];
                [mobileImgView setBackgroundColor:clearcolor];
                [mobileImgView setContentMode:UIViewContentModeScaleAspectFit];
                [mobileImgView setFrame:CGRectMake(30, 10, 10, 10)];
                [contentView addSubview:mobileImgView];
                NSString * text=@"";
                if(indexPath.row==1){
                    text =[delegate.languageDict objectForKey:@"promote_feature_list1"];
                }else if(indexPath.row==2){
                    text =[delegate.languageDict objectForKey:@"promote_feature_list2"];
                }else if(indexPath.row==3){
                    text =[delegate.languageDict objectForKey:@"promote_feature_list3"];
                }else if(indexPath.row==4){
                    text =[delegate.languageDict objectForKey:@"promote_feature_list4"];
                }
                
                
                CGRect textRect = [text boundingRectWithSize: CGSizeMake(delegate.windowWidth-60, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontRegular size:14]} context:nil];
                
                UILabel * DescriptionLabel = [[[UILabel alloc] init] autorelease];
                [DescriptionLabel setBackgroundColor:clearcolor];
                DescriptionLabel.numberOfLines=0;
                DescriptionLabel.lineBreakMode=NSLineBreakByWordWrapping;
                [DescriptionLabel setTextAlignment:NSTextAlignmentCenter];
                [DescriptionLabel setTextColor:headercolor];
                [DescriptionLabel setFrame:CGRectMake(50, 5, delegate.windowWidth-60, textRect.size.height+5)];
                [DescriptionLabel setText:text];
                [DescriptionLabel setFont:[UIFont fontWithName:appFontRegular size:14]];
                [DescriptionLabel setTextAlignment:NSTextAlignmentLeft];
                [contentView addSubview:DescriptionLabel];
            }
            
            
        }else if(indexPath.section==1){
            [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 70)];

            UIView * selectPlan = [[[UIView alloc] init] autorelease];
            [selectPlan setFrame:CGRectMake(5, 0, delegate.windowWidth-10, 70)];
            [selectPlan setBackgroundColor:whitecolor];
            [contentView addSubview:selectPlan];
            
           
            if(indexPath.row==0){
                UIImageView * triangleimg = [[[UIImageView alloc] init] autorelease];
                [triangleimg setFrame:CGRectMake((selectPlan.frame.size.width/2)-15, 0, 30, 15)];
                [triangleimg setImage:[UIImage imageNamed:@"triangleflow.png"]];
                [selectPlan addSubview:triangleimg];
                [triangleimg setContentMode:UIViewContentModeScaleAspectFit];
            }

            
            UILabel * PromotePeriodlbl = [[[UILabel alloc] init] autorelease];
            [PromotePeriodlbl setText:[[[[promoteArray objectAtIndex:0] objectForKey:@"other_promotions"] objectAtIndex:indexPath.row] objectForKey:@"name"]];
            [PromotePeriodlbl setFont:[UIFont fontWithName:appFontRegular size:15]];
            [PromotePeriodlbl setTextColor:headercolor];
            [PromotePeriodlbl setFrame:CGRectMake(20, 10, delegate.windowWidth-40, 20)];
            //    [itemLabel setBackgroundColor:redcolor];
            [selectPlan addSubview:PromotePeriodlbl];
            
            UILabel * pricelabel = [[[UILabel alloc] init] autorelease];
            [pricelabel setText:[NSString stringWithFormat:@"%@ %.2f",[[promoteArray objectAtIndex:0] objectForKey:@"currency_symbol"],[[[[[promoteArray objectAtIndex:0] objectForKey:@"other_promotions"] objectAtIndex:indexPath.row] objectForKey:@"price"] doubleValue]]];
            [pricelabel setFont:[UIFont fontWithName:appFontBold size:25]];
            [pricelabel setTextColor:headercolor];
            [pricelabel setFrame:CGRectMake(20, 20, delegate.windowWidth-40, 50)];
            [selectPlan addSubview:pricelabel];
            //    [ValidLabel setBackgroundColor:AppThemeColor];
            
            UILabel * dayslabel = [[[UILabel alloc] init] autorelease];
            [dayslabel setText:[NSString stringWithFormat:@"%@ %@",[[[[promoteArray objectAtIndex:0] objectForKey:@"other_promotions"] objectAtIndex:indexPath.row] objectForKey:@"days"],[delegate.languageDict objectForKey:@"days"]]];
            [dayslabel setFont:[UIFont fontWithName:appFontRegular size:15]];
            [dayslabel setTextColor:filterHeadercolor];
            [dayslabel setTextAlignment:NSTextAlignmentRight];
            [dayslabel setFrame:CGRectMake(selectPlan.frame.size.width-120, 0,100, 70)];
            [selectPlan addSubview:dayslabel];
            
            
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [PromotePeriodlbl setTextAlignment:NSTextAlignmentRight];
                [pricelabel setTextAlignment:NSTextAlignmentRight];
                [dayslabel setTextAlignment:NSTextAlignmentLeft];
                [dayslabel setFrame:CGRectMake(15, 0, 80, 70)];
            }
            if(selectedPlan==indexPath.row){
                UIView * selectedplan = [[[UIView alloc] init] autorelease];
                if([delegate.languageSelected isEqualToString:@"Arabic"]){
                    [selectedplan setFrame:CGRectMake(delegate.windowWidth-10, 0, 3, 70)];
                }else{
                    [selectedplan setFrame:CGRectMake(0, 0, 3, 70)];
                }
                [selectedplan setBackgroundColor:AppThemeColor];
                [selectPlan addSubview:selectedplan];
                [pricelabel setTextColor:AppThemeColor];

            }
            
        }
        else{
            [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 490)];
            contentView.layer.masksToBounds=YES;
            UIImageView *mobileImgView = [[[UIImageView alloc] init] autorelease];
            [mobileImgView setImage:[UIImage imageNamed:@"promote_ad.png"]];
            [mobileImgView setBackgroundColor:clearcolor];
            [mobileImgView setContentMode:UIViewContentModeScaleAspectFit];
            [mobileImgView setFrame:CGRectMake(20, 0, delegate.windowWidth-40, 220)];
            [contentView addSubview:mobileImgView];
            
            
            UILabel * productType = [[[UILabel alloc] init] autorelease];
            [productType setFont:[UIFont fontWithName:appFontRegular size:12]];
            [productType setTextColor:whitecolor];
            [productType setTextAlignment:NSTextAlignmentCenter];
            productType.layer.cornerRadius=2;
            productType.layer.masksToBounds=YES;
            productType.numberOfLines=2;
            [productType setText:[NSString stringWithFormat:@"\n%@",[delegate.languageDict objectForKey:@"ad"]]];
            [productType setBackgroundColor:NameColor];
            [productType setFrame:CGRectMake(mobileImgView.frame.size.width-productType.intrinsicContentSize.width-40, 87, productType.intrinsicContentSize.width+10, 30)];
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [productType setFrame:CGRectMake(50, 87, productType.intrinsicContentSize.width+10, 30)];
            }
            
//            [contentView addSubview:productType];

        }
        [cell.contentView setBackgroundColor:BackGroundColor];
        [cell.contentView addSubview:contentView];
        
    }
    return cell;
}


#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(tableView.tag==101){
        if(indexPath.section==1){
            selectedPlan=(int)indexPath.row;
            [AdvertisementTableview reloadData];
        }
    }
}

#pragma mark Button Action reload urgent and adv table

- (IBAction)UrgentBtnTapped:(id)sender {
    [UrgentTableview setHidden:NO];
    [AdvertisementTableview setHidden:YES];
    [UrgentTableview reloadData];
    UrgentBtn.titleLabel.font = [UIFont fontWithName:appFontRegular size:17];
    AdvBtn.titleLabel.font = [UIFont fontWithName:appFontRegular size:17];
    [UrgentBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
    [AdvBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
    [promoteBtn setTitle:[delegate.languageDict objectForKey:@"pay_and_highlight"] forState:UIControlStateNormal];
}

- (IBAction)AdvBtnTapped:(id)sender
{
    [AdvertisementTableview setHidden:NO];
    [UrgentTableview setHidden:YES];
    [AdvertisementTableview reloadData];
    UrgentBtn.titleLabel.font = [UIFont fontWithName:appFontRegular size:17];
    AdvBtn.titleLabel.font = [UIFont fontWithName:appFontRegular size:17];
    [UrgentBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
    [AdvBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
    [promoteBtn setTitle:[delegate.languageDict objectForKey:@"pay_and_promote"] forState:UIControlStateNormal];
}

#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

- (void)dealloc {
    [promoteBtn release];
    [PromoteView release];
    [super dealloc];
}


@end
