//
//  ThawaniPaymentPage.m
//  HSJoysale
//
//  Created by HTS-MAC2018 on 18/02/21.
//  Copyright © 2021 Hitasoft. All rights reserved.
//

#import "ThawaniPaymentPage.h"
#import "NSString+HTML.h"
#import "OrderScrollPage.h"
#import "ProfileDetailPage.h"
#import "AdvertiseHistory.h"

#import "AdvertiseHistory.h"
#import "AdvertisePage.h"
#import "Mysale.h"
#import "CheckoutPage.h"
#import "EditProfile.h"
#import "MysaleDetail.h"
@interface ThawaniPaymentPage ()

@end

@implementation ThawaniPaymentPage

#pragma  mark - View load

- (void)viewDidLoad {
//    pagefroms = @"";
    // self.webView.delegate = self;
    //class Initialization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    [self.navigationController setNavigationBarHidden:NO];
    NSLog(@"URLCONTEN :%@", _urlContent);
    //Apperance
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];
    self.Transaction_Completed = @"Not_completed";
    [self.view setBackgroundColor:BackGroundColor];
    if (is_iPhoneX){
        [mainView setFrame:CGRectMake(0, 1, delegate.windowWidth, delegate.windowHeight-100)];

    }else{
        [mainView setFrame:CGRectMake(0, 1, delegate.windowWidth, delegate.windowHeight-60)];
    }
    [self.view addSubview:mainView];
    
    [self loadingIndicator];

   detailWebView = [[[WKWebView alloc] init] autorelease];
       detailWebView.backgroundColor = whitecolor;
       [detailWebView setFrame:CGRectMake(0, 1, delegate.windowWidth,mainView.frame.size.height)];
    NSURLRequest *request = [NSURLRequest requestWithURL:[NSURL URLWithString:self.urlContent]];
    [detailWebView loadRequest:request];
    detailWebView.navigationDelegate = self;
       [detailWebView.scrollView setBounces:NO];
       [detailWebView.scrollView setBouncesZoom:NO];
    //Properties
    
    //indicator = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleWhiteLarge];
   // indicator.hidesWhenStopped = YES;
   // [self.view addSubview:indicator];
    //Function Call
    [mainView addSubview:detailWebView];
    [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];

    [self barButtonFunction :@""];
    [super viewDidLoad];
}
#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
#pragma barButtonFunctions
-(void) barButtonFunction :(NSString *)cancel
{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:whitecolor];
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    if (isAboveiOSVersion7)
    {
        negativeSpacer.width = -20;
    }
    else
    {
        negativeSpacer.width = -16;
    }
    
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:[UIColor clearColor]];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateNormal];
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateHighlighted];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    if ([cancel isEqual:@"success"]){
        [backBtn setHidden: YES];
    }else{
        [backBtn setHidden: NO];
    }
    
    
    
    UILabel * titleLabel = [[[UILabel alloc]init]autorelease];

    if ([_titlelbl  isEqual: @"Bankdetails"]){
        [titleLabel setText: @"Bank Details"];
    } else if ([_titlelbl  isEqual: @"terms"]) {
        [titleLabel setText: @"KEVIN EU"];
    } else {
        [titleLabel setText:@"Payment"];
    }
    
    
//    if ([self.viewType isEqualToString:@"insight"]) {
//        [titleLabel setText:[delegate.languageDict valueForKey:@"tips"]];
//    }else{
//        [titleLabel setText:[[helpContent objectAtIndex:0] objectForKey:@"page_name"]];
//    }
    [titleLabel setTextColor:AppTextColor];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleLabel setFrame:CGRectMake(50+[HSUtility adjustablePadding],7,delegate.windowWidth-100,30)];
    [leftNaviNaviButtonView addSubview:titleLabel];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}
//add
-(void) redirecttoCheckout:(NSString*)frompage {
    NSString *pagefrom;
    pagefrom=frompage;
}

#pragma mark- barButtonFunctions

-(void)backBtnTapped
{
    
    if ([_titlelbl isEqual:@"KEVIN EU"]){
        [self.navigationController popViewControllerAnimated:YES];
    }else{
        
   
    UIAlertController * alert = [UIAlertController
                                 alertControllerWithTitle:@"Alert"
                                 message:[delegate.languageDict objectForKey:@"cancelpaymentkevin"]
                                 preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction* yesButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"yes"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
                    [self stopLoading];
        [self.navigationController popViewControllerAnimated:YES];
                                }];
    
    UIAlertAction* noButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"no"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
                    [self stopLoading];
        [self dismissViewControllerAnimated:YES completion:nil];
        
                                }];
    [alert addAction:yesButton];
    [alert addAction:noButton];
    [self presentViewController:alert animated:YES completion:nil];
    
    }
}

//-(void) redirecttoCheckout:(NSString*)frompage {
//    pagefrom=frompage;
//}

-(void) redirecttoCheckouts:(NSString*)frompages {
    pagefroms=frompages;
}


#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:AppThemeColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth/2)-15, (delegate.windowHeight-150)/2, 30, 30)];
    [_multiColorLoader startAnimation];
    [self.view addSubview:_multiColorLoader];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
}
-(void) startLoading
{
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
    [self.view setUserInteractionEnabled:NO];
}
-(void) stopLoading
{
    dispatch_async(dispatch_get_main_queue(), ^{
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view setUserInteractionEnabled:YES];
    });
}

- (void)webView:(WKWebView *)webView didStartProvisionalNavigation:(WKNavigation *)navigation{

}

- (void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation{
//dispatch_async(dispatch_get_main_queue(), ^{
    
     [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
//});

}


- (void)webView:(WKWebView *)webView decidePolicyForNavigationAction:(WKNavigationAction *)navigationAction decisionHandler:(void (^)(WKNavigationActionPolicy))decisionHandler {

    NSURLRequest *request = navigationAction.request;
    // Do whatever you want with the request
    NSURL *url = request.URL;
    NSString *checkVal = url.absoluteString;

// UIAlertController * alert = [UIAlertController
//                              alertControllerWithTitle:@"Alert"
//                              message:checkVal
//                              preferredStyle:UIAlertControllerStyleAlert];
// UIAlertAction* yesButton = [UIAlertAction
//                             actionWithTitle:[delegate.languageDict objectForKey:@"yes"]
//                             style:UIAlertActionStyleDefault
//                             handler:^(UIAlertAction * action) {
//

    NSLog(@"SuccessBuyUrl: %@",checkVal);
//     if ([url.lastPathComponent isEqualToString:@"successbuy"]){
    if ([url.absoluteString containsString:@"successbuy"]){
         dispatch_async(dispatch_get_main_queue(), ^{
             if ([checkVal containsString: @"paymentId"]) {
                 [self barButtonFunction : @"success"];
                 NSLog(@"sucessss");
                 NSURL * urlconvert = [checkVal componentsSeparatedByString: @"="];
                 NSString* PaymentID = [urlconvert objectAtIndex:1];
                 NSURL * idconvert = [PaymentID componentsSeparatedByString: @"&"];
                 NSString* ID = [idconvert objectAtIndex:0];
                 NSLog(@"%@", ID);
       //          NSString * successID=[urlconvert objectAtIndex:3];
                 NSArray * currencycode = [[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"currency_code"] componentsSeparatedByString: @"-"];
                 NSString* csymbol = [currencycode objectAtIndex: 1];
                 NSNumber *a = [[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"shipping_cost"];
                 NSString *a1 = [NSString stringWithFormat:@"%@",a];
                 NSNumber *p = [[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"price"];
                 NSNumber *b = [[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"buyer_commission_price"];
                 NSString *b1 = [NSString stringWithFormat:@"%@",b];

                 NSString *p1 ;
                 if (delegate.offerPayment)
                 {
                     p1 = delegate.offer_price;
                 }
                 else
                 {
                     p1= [NSString stringWithFormat:@"%@",p];
                 }
                 NSString *p2 = [p1 stringByReplacingOccurrencesOfString:@
                                 "," withString:@""];
                 double c = [a1 doubleValue] + [p2 doubleValue] + [b1 doubleValue];
                 NSLog(@"%.02f",c);

                 //float total =[[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"shipping_cost"] floatValue]+[[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"price"] floatValue];

                 NSString * ordertotal = [NSString stringWithFormat:@"%.02f",c];

                 NSString * shipping_id = @"";
                 if([[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"type"] isEqual:@"pickup"]){
                     shipping_id = [NSString stringWithFormat:@"%@",[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"pickup_shippingid"]];
                 }else{
                     shipping_id = [NSString stringWithFormat:@"%@",[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"shippingid"]];
                }
                 if([url.absoluteString containsString:@"completed"])
                 {
                     

                     //
 //                    shipping_id=1109&item_id=2689&item_price=15&merchant_id=6023&api_password=0RWK9XM8&currency_code=EUR&api_username=joySale&shipping_fee=6&txn_id=b8230cb7-e052-4828-a54f-d2a722e31c20&seller_commission=0.75&user_id=6048&buyer_commission=1.05&order_total=22.05

 //                    [self buynowPayment:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@"2689" shipping_id: @"1109" merchant_id:@"6023" currency_code:@"EUR" item_price:@"15" shipping_fee:@"6" order_total:@"22.05" buyer_commission: @"1.05" txn_id:@"b8230cb7-e052-4828-a54f-d2a722e31c20" seller_commission:@"0.75"];


//                     [self buynowPayment:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"id"] shipping_id: shipping_id merchant_id:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"seller_id"] currency_code:csymbol item_price:p2 shipping_fee:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"shipping_cost"] order_total:ordertotal buyer_commission: [[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"buyer_commission_price"] txn_id:ID seller_commission:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"seller_commission_price"] offer_id:delegate.offer_id];
                     dispatch_async(dispatch_get_main_queue(), ^{
                                         [self stopLoading];
                         
                         
                         
                         
                         UIAlertController * alert = [UIAlertController
                                                      alertControllerWithTitle:@"Success"
                                                      message:[delegate.languageDict objectForKey:@"buynowsuccess"]
                                                      preferredStyle:UIAlertControllerStyleAlert];
                         UIAlertAction* yesButton = [UIAlertAction
                                                     actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                     style:UIAlertActionStyleDefault
                                                     handler:^(UIAlertAction * action) {
                                         [self stopLoading];

                             delegate.promoteProduct=@"YES";
                             delegate.offerPayment = NO;
                             OrderScrollPage * OrderScrollPageObj = [[OrderScrollPage alloc]init];
                             [self.navigationController pushViewController:OrderScrollPageObj animated:YES];
                             [OrderScrollPageObj release];
                             
                                                     }];
                         [alert addAction:yesButton];
                         [self presentViewController:alert animated:YES completion:nil];

                                                         
             //                                  };
                 

 //
                   });
                 }


                 else

                 {
                     UIAlertController * alert = [UIAlertController
                                                  alertControllerWithTitle:@"cancel"
                                                  message:[delegate.languageDict objectForKey:@"cancelled"]
                                                  preferredStyle:UIAlertControllerStyleAlert];
                     UIAlertAction* yesButton = [UIAlertAction
                                                 actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                 style:UIAlertActionStyleDefault
                                                 handler:^(UIAlertAction * action) {
                         [self.navigationController popViewControllerAnimated:true];
                                                 }];
                     [alert addAction:yesButton];
                     [self presentViewController:alert animated:YES completion:nil];

                 }

             }else{
                 NSLog(@"%@", checkVal);
             }


                            });
//     }else if ([url.lastPathComponent isEqualToString:@"successpromotion"]){
    }else if ([url.absoluteString containsString:@"successpromotion"]){
         dispatch_async(dispatch_get_main_queue(), ^{
                 [self barButtonFunction : @"success"];
                 NSURL * urlconvert = [checkVal componentsSeparatedByString: @"="];
                 NSString* PaymentID = [urlconvert objectAtIndex: 1];
                 NSURL * idconvert = [PaymentID componentsSeparatedByString: @"&"];
                 NSString* ID = [idconvert objectAtIndex: 0];
                 NSLog(@"%@", ID);
            //    NSString * successID=[urlconvert objectAtIndex:3];
             if([url.absoluteString containsString:@"completed"])
             {
                 NSLog(@"The printing Log : %@", checkVal);

                 dispatch_async(dispatch_get_main_queue(), ^{
                     UIAlertController * alert = [UIAlertController
                                                  alertControllerWithTitle:[delegate.languageDict objectForKey:@"success"]
                                                  message:[delegate.languageDict objectForKey:@"your_promotion_was_activated_successfully"]
                                                  preferredStyle:UIAlertControllerStyleAlert];
                     
                     
                     
                     UIAlertAction* noButton = [UIAlertAction
                                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                style:UIAlertActionStyleDefault
                                                handler:^(UIAlertAction * action) {
                         //Handle no, thanks button
                         [delegate.userIDArray removeAllObjects];
                         [delegate.userIDArray addObject:[[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]];
                         ProfileDetailPage * newProfilePageObj;
                         newProfilePageObj = [[ProfileDetailPage alloc]initWithNibName:@"ProfileDetailPage" bundle:nil];
                         [newProfilePageObj loadingUserDetails:[[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]];
                         self.Transaction_Completed = @"completed";
                         [self.navigationController pushViewController:newProfilePageObj animated:NO];
                         delegate.PromotionSuccessFlag = YES;
                         [newProfilePageObj release];
                     }];
                     
                     [alert addAction:noButton];
                     if ([self.Transaction_Completed  isEqual: @"completed"]){
                         
                     }else{
                         [self presentViewController:alert animated:YES completion:nil];
                     }
                     
                     [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                 });
     //        [self postNonceToServer:ID];
             }
             else
             {
                 UIAlertController * alert = [UIAlertController
                                              alertControllerWithTitle:@"cancel"
                                              message:[delegate.languageDict objectForKey:@"cancelled"]
                                              preferredStyle:UIAlertControllerStyleAlert];
                 UIAlertAction* yesButton = [UIAlertAction
                                             actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                             style:UIAlertActionStyleDefault
                                             handler:^(UIAlertAction * action) {
                     [self.navigationController popViewControllerAnimated:true];
                                             }];
                 [alert addAction:yesButton];
                 [self presentViewController:alert animated:YES completion:nil];
             }

         });

     }
//    else if ([checkVal containsString:@"successbanner"]){
    else if ([url.absoluteString containsString:@"successbanner"]){
         dispatch_async(dispatch_get_main_queue(), ^{
             [self barButtonFunction : @"success"];
             NSURL * urlconvert = [checkVal componentsSeparatedByString: @"="];
             NSString* PaymentID = [urlconvert objectAtIndex: 1];
             NSURL * idconvert = [PaymentID componentsSeparatedByString: @"&"];
             NSString* ID = [idconvert objectAtIndex: 0];

             NSLog(@"%@", ID);
        //     NSString * successID=[urlconvert objectAtIndex:3];
             if([url.absoluteString containsString:@"completed"])
          {
              dispatch_async(dispatch_get_main_queue(), ^{
                  NSUserDefaults*defaultuser=[NSUserDefaults standardUserDefaults];
                  [defaultuser removeObjectForKey:@"bennername"];
                  [defaultuser removeObjectForKey:@"webbenner"];
                  [defaultuser removeObjectForKey:@"applink"];
                  [defaultuser removeObjectForKey:@"start"];
                  [defaultuser removeObjectForKey:@"weblink"];
                  [defaultuser removeObjectForKey:@"end"];
                  
                  UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"success"] message:[delegate.languageDict valueForKey:@"banner_added_successfully"] preferredStyle:UIAlertControllerStyleAlert];
                                 [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"ok"] style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
                                     ProfileDetailPage * newProfilePageObj;
                                     newProfilePageObj = [[ProfileDetailPage alloc]initWithNibName:@"ProfileDetailPage" bundle:nil];
                                     [newProfilePageObj loadingUserDetails:[[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]];

                                     [self.navigationController pushViewController:newProfilePageObj animated:NO];
                                     delegate.PromotionSuccessFlag = YES;
                                     [newProfilePageObj release];
                                     
//                                               [self.navigationController popViewControllerAnimated:true];

//                                               AdvertiseHistory * adObj = [[AdvertiseHistory alloc]init];
//                                               [self.navigationController pushViewController:adObj animated:YES];
//                                               [adObj release];
//                                            //   [self.navigationController popViewControllerAnimated:YES];
                  }]];
                     //  Present action sheet.
                                 [self.navigationController presentViewController:actionSheet animated:YES completion:nil];
             });
   //           [self addBannerService:ID];
          }
            else
            {
                UIAlertController * alert = [UIAlertController
                                             alertControllerWithTitle:@"cancel"
                                             message:[delegate.languageDict objectForKey:@"cancelled"]
                                             preferredStyle:UIAlertControllerStyleAlert];
                UIAlertAction* yesButton = [UIAlertAction
                                            actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                            style:UIAlertActionStyleDefault
                                            handler:^(UIAlertAction * action) {
                    [self.navigationController popViewControllerAnimated:true];
                                            }];
                [alert addAction:yesButton];
                [self presentViewController:alert animated:YES completion:nil];
            }

         });
     }
    else if ([url.absoluteString containsString:@"bankresponse"]){
         dispatch_async(dispatch_get_main_queue(), ^{

             [self barButtonFunction : @"success"];
             NSURL * urlconvert = [checkVal componentsSeparatedByString: @"bank="];
             NSString* PaymentID = [urlconvert objectAtIndex: 1];
             NSURL * idconvert = [PaymentID componentsSeparatedByString: @"&"];
             NSString* ID = [idconvert objectAtIndex: 0];

             NSLog(@"dkfbkdfsjk");

             NSString * message =[delegate.languageDict objectForKey:@"bank_added_success"];


             if([pagefroms isEqualToString:@"paymentinfo"]){

                 NSArray *viewControllers = [[self navigationController] viewControllers];
                 for( int i=0;i<[viewControllers count];i++){
                     id obj=[viewControllers objectAtIndex:i];
                     if([obj isKindOfClass:[MysaleDetail class]]){
                         message =[NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"bank_added_success"],[delegate.languageDict objectForKey:@"status_changed_to_processing"]];
                         break;
                     }
                 }
             }


                               UIAlertController * alert = [UIAlertController
                                                             alertControllerWithTitle:@"Success"
                                                             message:message
                                                             preferredStyle:UIAlertControllerStyleAlert];
                                UIAlertAction* yesButton = [UIAlertAction
                                                            actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                            style:UIAlertActionStyleDefault
                                                            handler:^(UIAlertAction * action) {

                                                [self stopLoading];


                                    if([pagefroms isEqualToString:@"paymentinfo"]){
                                        delegate.BankFlag = TRUE;

                                        NSArray *viewControllers = [[self navigationController] viewControllers];
                                        for( int i=0;i<[viewControllers count];i++){
                                            id obj=[viewControllers objectAtIndex:i];
                                            if([obj isKindOfClass:[MysaleDetail class]]){
                                                [[self navigationController] popToViewController:obj animated:YES];
                                                return;
                                            }
                                        }
                                    }

 //                                   else {
 //
 ////                                       NSArray *viewControllers = [[self navigationController] viewControllers];
 ////                                       for( int i=0;i<[viewControllers count];i++){
 ////                                           id obj=[viewControllers objectAtIndex:i];
 ////                                           if([obj isKindOfClass:[EditProfile class]]){
 ////                                               [[self navigationController] popToViewController:obj animated:YES];
 ////                                               return;
 ////                                           }
 ////                                       }
 //                                       [self.navigationController popViewControllerAnimated:true];
 //                                   }

                                    NSArray *viewControllers = [[self navigationController] viewControllers];
                                    for( int i=0;i<[viewControllers count];i++){
                                       id obj=[viewControllers objectAtIndex:i];
                                       if([obj isKindOfClass:[EditProfile class]]){
                                            [[self navigationController] popToViewController:obj animated:YES];
                                           return;
                                        }
                                    }


                                                            }];
                                [alert addAction:yesButton];
                                [self presentViewController:alert animated:YES completion:nil];

                            });
     }
    
/* }];

 UIAlertAction* noButton = [UIAlertAction
                             actionWithTitle:[delegate.languageDict objectForKey:@"no"]
                             style:UIAlertActionStyleDefault
                             handler:^(UIAlertAction * action) {
                 [self stopLoading];
     [self dismissViewControllerAnimated:YES completion:nil];

                             }];
 [alert addAction:yesButton];
// [alert addAction:noButton];
    
 [self presentViewController:alert animated:YES completion:nil];*/
    
    decisionHandler(WKNavigationActionPolicyAllow);
    

}


//- (void)webView:(WKWebView *)webView decidePolicyForNavigationAction1:(WKNavigationAction *)navigationAction decisionHandler:(void (^)(WKNavigationActionPolicy))decisionHandler {
//
//    NSURLRequest *request = navigationAction.request;
//    // Do whatever you want with the request
//    NSURL *url = request.URL;
//    NSString *checkVal = url.absoluteString;
//
//    NSLog(@"%@", checkVal);
//    if ([url.lastPathComponent isEqualToString:@"successbuy"]){
//        dispatch_async(dispatch_get_main_queue(), ^{
//            if ([checkVal containsString: @"paymentId"]) {
//                [self barButtonFunction : @"success"];
//                NSLog(@"sucessss");
//                NSURL * urlconvert = [checkVal componentsSeparatedByString: @"="];
//                NSString* PaymentID = [urlconvert objectAtIndex:1];
//                NSURL * idconvert = [PaymentID componentsSeparatedByString: @"&"];
//                NSString* ID = [idconvert objectAtIndex:0];
//                NSLog(@"%@", ID);
//                NSString * successID=[urlconvert objectAtIndex:3];
//                NSArray * currencycode = [[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"currency_code"] componentsSeparatedByString: @"-"];
//                NSString* csymbol = [currencycode objectAtIndex: 1];
//                NSNumber *a = [[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"shipping_cost"];
//                NSString *a1 = [NSString stringWithFormat:@"%@",a];
//                NSNumber *p = [[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"price"];
//                NSNumber *b = [[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"buyer_commission_price"];
//                NSString *b1 = [NSString stringWithFormat:@"%@",b];
//
//                NSString *p1 ;
//                if (delegate.offerPayment)
//                {
//                    p1 = delegate.offer_price;
//                }
//                else
//                {
//                    p1= [NSString stringWithFormat:@"%@",p];
//                }
//                NSString *p2 = [p1 stringByReplacingOccurrencesOfString:@
//                                "," withString:@""];
//                double c = [a1 doubleValue] + [p2 doubleValue] + [b1 doubleValue];
//                NSLog(@"%.02f",c);
//
//                //float total =[[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"shipping_cost"] floatValue]+[[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"price"] floatValue];
//
//                NSString * ordertotal = [NSString stringWithFormat:@"%.02f",c];
//
//                NSString * shipping_id = @"";
//                if([[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"type"] isEqual:@"pickup"]){
//                    shipping_id = [NSString stringWithFormat:@"%@",[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"pickup_shippingid"]];
//                }else{
//                    shipping_id = [NSString stringWithFormat:@"%@",[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"shippingid"]];
//               }
//                if([successID isEqualToString:@"completed"])
//                {
//
//                    //
////                    shipping_id=1109&item_id=2689&item_price=15&merchant_id=6023&api_password=0RWK9XM8&currency_code=EUR&api_username=joySale&shipping_fee=6&txn_id=b8230cb7-e052-4828-a54f-d2a722e31c20&seller_commission=0.75&user_id=6048&buyer_commission=1.05&order_total=22.05
//
////                    [self buynowPayment:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@"2689" shipping_id: @"1109" merchant_id:@"6023" currency_code:@"EUR" item_price:@"15" shipping_fee:@"6" order_total:@"22.05" buyer_commission: @"1.05" txn_id:@"b8230cb7-e052-4828-a54f-d2a722e31c20" seller_commission:@"0.75"];
//
//
//                    [self buynowPayment:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"id"] shipping_id: shipping_id merchant_id:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"seller_id"] currency_code:csymbol item_price:p2 shipping_fee:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"shipping_cost"] order_total:ordertotal buyer_commission: [[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"buyer_commission_price"] txn_id:ID seller_commission:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"seller_commission_price"] offer_id:delegate.offer_id];
//                }
//
//
//                else
//
//                {
//                    UIAlertController * alert = [UIAlertController
//                                                 alertControllerWithTitle:@"cancel"
//                                                 message:[delegate.languageDict objectForKey:@"cancelled"]
//                                                 preferredStyle:UIAlertControllerStyleAlert];
//                    UIAlertAction* yesButton = [UIAlertAction
//                                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
//                                                style:UIAlertActionStyleDefault
//                                                handler:^(UIAlertAction * action) {
//                        [self.navigationController popViewControllerAnimated:true];
//                                                }];
//                    [alert addAction:yesButton];
//                    [self presentViewController:alert animated:YES completion:nil];
//
//                }
//
//            }else{
//                NSLog(@"%@", checkVal);
//            }
//
//
//                           });
//    }else if ([url.lastPathComponent isEqualToString:@"successpromotion"]){
//        dispatch_async(dispatch_get_main_queue(), ^{
//                [self barButtonFunction : @"success"];
//                NSURL * urlconvert = [checkVal componentsSeparatedByString: @"="];
//                NSString* PaymentID = [urlconvert objectAtIndex: 1];
//                NSURL * idconvert = [PaymentID componentsSeparatedByString: @"&"];
//                NSString* ID = [idconvert objectAtIndex: 0];
//                NSLog(@"%@", ID);
//               NSString * successID=[urlconvert objectAtIndex:3];
//            if([successID isEqualToString:@"completed"])
//            {
//            [self postNonceToServer:ID];
//            }
//            else
//            {
//                UIAlertController * alert = [UIAlertController
//                                             alertControllerWithTitle:@"cancel"
//                                             message:[delegate.languageDict objectForKey:@"cancelled"]
//                                             preferredStyle:UIAlertControllerStyleAlert];
//                UIAlertAction* yesButton = [UIAlertAction
//                                            actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
//                                            style:UIAlertActionStyleDefault
//                                            handler:^(UIAlertAction * action) {
//                    [self.navigationController popViewControllerAnimated:true];
//                                            }];
//                [alert addAction:yesButton];
//                [self presentViewController:alert animated:YES completion:nil];
//            }
//
//        });
//
//    }else if ([checkVal containsString:@"successbanner"]){
//        dispatch_async(dispatch_get_main_queue(), ^{
//            [self barButtonFunction : @"success"];
//            NSURL * urlconvert = [checkVal componentsSeparatedByString: @"="];
//            NSString* PaymentID = [urlconvert objectAtIndex: 1];
//            NSURL * idconvert = [PaymentID componentsSeparatedByString: @"&"];
//            NSString* ID = [idconvert objectAtIndex: 0];
//
//            NSLog(@"%@", ID);
//            NSString * successID=[urlconvert objectAtIndex:3];
//         if([successID isEqualToString:@"completed"])
//         {
//             [self addBannerService:ID];
//         }
//           else
//           {
//               UIAlertController * alert = [UIAlertController
//                                            alertControllerWithTitle:@"cancel"
//                                            message:[delegate.languageDict objectForKey:@"cancelled"]
//                                            preferredStyle:UIAlertControllerStyleAlert];
//               UIAlertAction* yesButton = [UIAlertAction
//                                           actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
//                                           style:UIAlertActionStyleDefault
//                                           handler:^(UIAlertAction * action) {
//                   [self.navigationController popViewControllerAnimated:true];
//                                           }];
//               [alert addAction:yesButton];
//               [self presentViewController:alert animated:YES completion:nil];
//           }
//
//        });
//    }
//    else if ([url.lastPathComponent isEqualToString:@"bankresponse"]){
//        dispatch_async(dispatch_get_main_queue(), ^{
//
//            [self barButtonFunction : @"success"];
//            NSURL * urlconvert = [checkVal componentsSeparatedByString: @"bank="];
//            NSString* PaymentID = [urlconvert objectAtIndex: 1];
//            NSURL * idconvert = [PaymentID componentsSeparatedByString: @"&"];
//            NSString* ID = [idconvert objectAtIndex: 0];
//
//            NSLog(@"dkfbkdfsjk");
//
//            NSString * message =[delegate.languageDict objectForKey:@"bank_added_success"];
//
//
//            if([pagefroms isEqualToString:@"paymentinfo"]){
//
//                NSArray *viewControllers = [[self navigationController] viewControllers];
//                for( int i=0;i<[viewControllers count];i++){
//                    id obj=[viewControllers objectAtIndex:i];
//                    if([obj isKindOfClass:[MysaleDetail class]]){
//                        message =[NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"bank_added_success"],[delegate.languageDict objectForKey:@"status_changed_to_processing"]];
//                        break;
//                    }
//                }
//            }
//
//
//                              UIAlertController * alert = [UIAlertController
//                                                            alertControllerWithTitle:@"Success"
//                                                            message:message
//                                                            preferredStyle:UIAlertControllerStyleAlert];
//                               UIAlertAction* yesButton = [UIAlertAction
//                                                           actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
//                                                           style:UIAlertActionStyleDefault
//                                                           handler:^(UIAlertAction * action) {
//                                               [self stopLoading];
//
//
//                                   if([pagefroms isEqualToString:@"paymentinfo"]){
//                                       delegate.BankFlag = TRUE;
//
//                                       NSArray *viewControllers = [[self navigationController] viewControllers];
//                                       for( int i=0;i<[viewControllers count];i++){
//                                           id obj=[viewControllers objectAtIndex:i];
//                                           if([obj isKindOfClass:[MysaleDetail class]]){
//                                               [[self navigationController] popToViewController:obj animated:YES];
//                                               return;
//                                           }
//                                       }
//                                   }
//
////                                   else {
////
//////                                       NSArray *viewControllers = [[self navigationController] viewControllers];
//////                                       for( int i=0;i<[viewControllers count];i++){
//////                                           id obj=[viewControllers objectAtIndex:i];
//////                                           if([obj isKindOfClass:[EditProfile class]]){
//////                                               [[self navigationController] popToViewController:obj animated:YES];
//////                                               return;
//////                                           }
//////                                       }
////                                       [self.navigationController popViewControllerAnimated:true];
////                                   }
//
//                                   NSArray *viewControllers = [[self navigationController] viewControllers];
//                                   for( int i=0;i<[viewControllers count];i++){
//                                      id obj=[viewControllers objectAtIndex:i];
//                                      if([obj isKindOfClass:[EditProfile class]]){
//                                           [[self navigationController] popToViewController:obj animated:YES];
//                                          return;
//                                       }
//                                   }
//
//
//                                                           }];
//                               [alert addAction:yesButton];
//                               [self presentViewController:alert animated:YES completion:nil];
//
//                           });
//    }
//
//
//    decisionHandler(WKNavigationActionPolicyAllow);
//}
/*
-(void)addBannerService :(NSString *)ID{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }
    else
    {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@addbannerkevinpayment",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&currency_code=%@&price=%@&app_banner_url=%@&web_banner_url=%@&app_banner_link=%@&web_banner_link=%@&start_date=%@&end_date=%@&txn_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[NSUserDefaults standardUserDefaults]stringForKey:@"currencycode"],[[NSUserDefaults standardUserDefaults]stringForKey:@"priceday"],[[NSUserDefaults standardUserDefaults]stringForKey:@"bennername"],[[NSUserDefaults standardUserDefaults]stringForKey:@"webbenner"],[[NSUserDefaults standardUserDefaults]stringForKey:@"applink"],[[NSUserDefaults standardUserDefaults]stringForKey:@"weblink"],[[NSUserDefaults standardUserDefaults]stringForKey:@"start"],[[NSUserDefaults standardUserDefaults]stringForKey:@"end"],ID];
            
            
            NSLog(@"REQUEST %@ ",userUpdate);
            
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
                    NSLog(@"RESPONSE %@ ",responseDictionary);
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                    {

                        
                        dispatch_async(dispatch_get_main_queue(), ^{
                            NSUserDefaults*defaultuser=[NSUserDefaults standardUserDefaults];
                            [defaultuser removeObjectForKey:@"bennername"];
                            [defaultuser removeObjectForKey:@"webbenner"];
                            [defaultuser removeObjectForKey:@"applink"];
                            [defaultuser removeObjectForKey:@"start"];
                            [defaultuser removeObjectForKey:@"weblink"];
                            [defaultuser removeObjectForKey:@"end"];
                            
                            UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"success"] message:[delegate.languageDict valueForKey:@"banner_added_successfully"] preferredStyle:UIAlertControllerStyleAlert];
                                           [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"ok"] style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
                                               ProfileDetailPage * newProfilePageObj;
                                               newProfilePageObj = [[ProfileDetailPage alloc]initWithNibName:@"ProfileDetailPage" bundle:nil];
                                               [newProfilePageObj loadingUserDetails:[[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]];

                                               [self.navigationController pushViewController:newProfilePageObj animated:NO];
                                               delegate.PromotionSuccessFlag = YES;
                                               [newProfilePageObj release];
                                               
//                                               [self.navigationController popViewControllerAnimated:true];

//                                               AdvertiseHistory * adObj = [[AdvertiseHistory alloc]init];
//                                               [self.navigationController pushViewController:adObj animated:YES];
//                                               [adObj release];
//                                            //   [self.navigationController popViewControllerAnimated:YES];
                            }]];
                               //  Present action sheet.
                                           [self.navigationController presentViewController:actionSheet animated:YES completion:nil];
                       });
                        
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }
                    //                    [self stopLoading];
                    });
                    }
                
            }];
            [dataTask resume];
        });
    }
}

- (void)postNonceToServer :(NSString *)ID {
    

    
    {
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@promotionkevinpayment",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate ;
        NSString *currenctData = [[promoteArray objectAtIndex:0] objectForKey:@"currency_code"];
        NSString *curreny_str = [currenctData stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
      //  if (UrgentTableview.hidden == NO)
     //   {
        
    //        userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&item_id=%@&promotion_id=0&currency_code=%@&txn_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[_promote objectAtIndex:0],curreny_str,ID];
        
        
        
//        }
//        else
//        {
        userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&item_id=%@&promotion_id=%@&currency_code=%@&txn_id=%@&",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],_promote,[_prodctpromote objectAtIndex:0],[[NSUserDefaults standardUserDefaults]stringForKey:@"currencysymbol"],ID];
//        }
        NSLog(@"userUpdate promo:%@",userUpdate);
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
                                          UIAlertController * alert = [UIAlertController
                                                                       alertControllerWithTitle:[delegate.languageDict objectForKey:@"success"]
                                                                       message:[delegate.languageDict objectForKey:@"your_promotion_was_activated_successfully"]
                                                                       preferredStyle:UIAlertControllerStyleAlert];
                  
                  
                  
                                          UIAlertAction* noButton = [UIAlertAction
                                                                     actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                                     style:UIAlertActionStyleDefault
                                                                     handler:^(UIAlertAction * action) {
                                                                         //Handle no, thanks button
                                                                         [delegate.userIDArray removeAllObjects];
                                                                         [delegate.userIDArray addObject:[[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]];
                                                                         ProfileDetailPage * newProfilePageObj;
                                                                         newProfilePageObj = [[ProfileDetailPage alloc]initWithNibName:@"ProfileDetailPage" bundle:nil];
                                                                         [newProfilePageObj loadingUserDetails:[[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]];
                  
                                                                         [self.navigationController pushViewController:newProfilePageObj animated:NO];
                                                                         delegate.PromotionSuccessFlag = YES;
                                                                         [newProfilePageObj release];
                                                                     }];
                  
                                          [alert addAction:noButton];
                  
                                          [self presentViewController:alert animated:YES completion:nil];
                  
                                          [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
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



-(void)buynowPayment:(NSString *)api_username api_password:(NSString *)api_password user_id:(NSString *)user_id item_id:(NSString *)item_id shipping_id:(NSString *)shipping_id merchant_id:(NSString *)merchant_id currency_code:(NSString *)currency_code item_price:(NSString *)item_price shipping_fee:(NSString *)shipping_fee order_total:(NSString *)order_total buyer_commission:(NSString *)buyer_commission txn_id :(NSString *)txn_id seller_commission:(NSString *)seller_commission offer_id:(NSString *)offer_id
{
   NSLog(@"api_username:%@ api_password:%@ user_id:%@ item_id:%@ shipping_id:%@ merchant_id:%@ currency_code:%@ item_price:%@ shipping_fee:%@ order_total:%@buyer_commission",api_username,api_password,user_id,item_id,shipping_id,merchant_id,currency_code,item_price,shipping_fee,order_total,buyer_commission,seller_commission);
    
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@buynowkevinpayment",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@&shipping_id=%@&merchant_id=%@&currency_code=%@&item_price=%@&shipping_fee=%@&order_total=%@&buyer_commission=%@&txn_id=%@&seller_commission=%@&offer_id=%@",restAuth,user_id,item_id,shipping_id,merchant_id,currency_code,item_price,shipping_fee,order_total,buyer_commission,txn_id,seller_commission,offer_id];
        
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
                                        [self stopLoading];
                        
                        
                        
                        
                        UIAlertController * alert = [UIAlertController
                                                     alertControllerWithTitle:@"Success"
                                                     message:[delegate.languageDict objectForKey:@"buynowsuccess"]
                                                     preferredStyle:UIAlertControllerStyleAlert];
                        UIAlertAction* yesButton = [UIAlertAction
                                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                    style:UIAlertActionStyleDefault
                                                    handler:^(UIAlertAction * action) {
                                        [self stopLoading];

                            delegate.promoteProduct=@"YES";
                            delegate.offerPayment = NO;
                            OrderScrollPage * OrderScrollPageObj = [[OrderScrollPage alloc]init];
                            [self.navigationController pushViewController:OrderScrollPageObj animated:YES];
                            [OrderScrollPageObj release];
                            
                                                    }];
                        [alert addAction:yesButton];
                        [self presentViewController:alert animated:YES completion:nil];

                                                        
            //                                  };
                

//
                  });
                    

                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"false"]){
                    [self stopLoading];
                 //   [HSUtility adminDisable];
                    
                }else
                {
                    [self stopLoading];
                   // [backBtn setEnabled:YES];
                }
            }
        
        }];
        [dataTask resume];
}
*/




#pragma mark - LoadContent

-(void)loadcontent:(NSMutableArray *)helpcontent
{
//    helpContent = [[NSMutableArray alloc] init];
//    [helpContent addObject:helpcontent];
}
-(void)PromotionData:(NSString *)ID{
    _prodctpromote = [[NSMutableArray alloc] init];
    [_prodctpromote addObject:ID];
}

#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

- (void)dealloc {
    [mainView release];
    [super dealloc];
}
@end
