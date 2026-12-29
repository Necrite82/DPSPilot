-- Rotations of WoWSims Forever (MIT, see LICENSE-WoWSims.txt), commit 30d602a, unchanged.
-- Written by tools/build_lists.py: do not edit by hand.
local _, ns = ...
ns.lists = {}

-- ui/specs/druid/feralcat/apls/adaptive.apl.siml
ns.lists.cat = {
	["priorityList"] = {
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 9907,
					},
				},
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["spellIsKnown"] = {
									["spellId"] = {
										["spellId"] = 9907,
									},
								},
							},
							{
								["auraShouldRefresh"] = {
									["auraId"] = {
										["spellId"] = 9907,
									},
									["sourceUnit"] = {
										["type"] = "CurrentTarget",
									},
									["maxOverlap"] = {
										["const"] = {
											["val"] = "0s",
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 9867,
					},
				},
				["condition"] = {
					["auraIsActive"] = {
						["auraId"] = {
							["spellId"] = 9913,
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["itemId"] = 0,
					},
				},
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["spellIsKnown"] = {
									["spellId"] = {
										["itemId"] = 0,
									},
								},
							},
							{
								["variableRef"] = {
									["name"] = "ready_to_activate_mcp",
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 768,
					},
				},
				["condition"] = {
					["not"] = {
						["val"] = {
							["auraIsActive"] = {
								["auraId"] = {
									["spellId"] = 768,
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 22829,
					},
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "final_global_bite",
					},
				},
			},
		},
		{
			["action"] = {
				["autocastOtherCooldowns"] = {},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["itemId"] = 0,
					},
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "mana_potion_fits_and_is_needed",
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 1259799,
					},
				},
				["condition"] = {
					["spellIsKnown"] = {
						["spellId"] = {
							["spellId"] = 1259799,
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 22829,
					},
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "midfight_bite_is_worthwhile",
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 22829,
					},
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "bleed_immune_bite_is_ready",
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 1322605,
					},
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "shifting_power_ready",
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["itemId"] = 0,
					},
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "tea_is_selected_and_energy_is_low",
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["itemId"] = 0,
					},
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "demonic_rune_can_restore_mana_after_tea",
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["itemId"] = 0,
					},
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "dark_rune_can_restore_mana_after_tea",
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["itemId"] = 0,
					},
				},
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["spellIsKnown"] = {
									["spellId"] = {
										["itemId"] = 0,
									},
								},
							},
							{
								["auraIsActive"] = {
									["auraId"] = {
										["spellId"] = 768,
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 22829,
					},
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "fight_end_bite_is_worthwhile",
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 9830,
					},
				},
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["auraIsActive"] = {
									["auraId"] = {
										["spellId"] = 768,
									},
								},
							},
							{
								["auraIsActive"] = {
									["auraId"] = {
										["spellId"] = 16870,
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 9896,
					},
				},
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["auraIsActive"] = {
									["auraId"] = {
										["spellId"] = 768,
									},
								},
							},
							{
								["variableRef"] = {
									["name"] = "rip_due",
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 9904,
					},
				},
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["auraIsActive"] = {
									["auraId"] = {
										["spellId"] = 768,
									},
								},
							},
							{
								["variableRef"] = {
									["name"] = "rake_due",
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 9830,
					},
				},
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["auraIsActive"] = {
									["auraId"] = {
										["spellId"] = 768,
									},
								},
							},
							{
								["talentIsKnown"] = {
									["talentId"] = {
										["spellId"] = 16966,
									},
								},
							},
							{
								["cmp"] = {
									["op"] = "OpGe",
									["lhs"] = {
										["currentEnergy"] = {},
									},
									["rhs"] = {
										["spellCurrentCost"] = {
											["spellId"] = {
												["spellId"] = 9830,
											},
										},
									},
								},
							},
							{
								["variableRef"] = {
									["name"] = "paid_builder_fits_the_energy_pool",
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 9850,
					},
				},
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["auraIsActive"] = {
									["auraId"] = {
										["spellId"] = 768,
									},
								},
							},
							{
								["not"] = {
									["val"] = {
										["talentIsKnown"] = {
											["talentId"] = {
												["spellId"] = 16966,
											},
										},
									},
								},
							},
							{
								["cmp"] = {
									["op"] = "OpGe",
									["lhs"] = {
										["currentEnergy"] = {},
									},
									["rhs"] = {
										["spellCurrentCost"] = {
											["spellId"] = {
												["spellId"] = 9850,
											},
										},
									},
								},
							},
							{
								["variableRef"] = {
									["name"] = "paid_builder_fits_the_energy_pool",
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 9850,
					},
				},
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["variableRef"] = {
									["name"] = "claw_can_replace_shred",
								},
							},
							{
								["cmp"] = {
									["op"] = "OpGe",
									["lhs"] = {
										["currentEnergy"] = {},
									},
									["rhs"] = {
										["spellCurrentCost"] = {
											["spellId"] = {
												["spellId"] = 9850,
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 29166,
					},
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "innervate_can_restore_needed_mana",
					},
				},
			},
		},
	},
	["groups"] = {},
	["valueVariables"] = {
		{
			["name"] = "shifting_power_energy_ceiling",
			["value"] = {
				["const"] = {
					["val"] = "53",
				},
			},
		},
		{
			["name"] = "howling_shifting_power_energy_ceiling",
			["value"] = {
				["const"] = {
					["val"] = "48",
				},
			},
		},
		{
			["name"] = "howling_shifting_power_cooldown_cutoff",
			["value"] = {
				["const"] = {
					["val"] = "8s",
				},
			},
		},
		{
			["name"] = "tea_energy_ceiling",
			["value"] = {
				["const"] = {
					["val"] = "15",
				},
			},
		},
		{
			["name"] = "rip_target_cp",
			["value"] = {
				["const"] = {
					["val"] = "4",
				},
			},
		},
		{
			["name"] = "preferred_rip_cp",
			["value"] = {
				["const"] = {
					["val"] = "5",
				},
			},
		},
		{
			["name"] = "rip_minimum_fight_left",
			["value"] = {
				["const"] = {
					["val"] = "8s",
				},
			},
		},
		{
			["name"] = "rake_minimum_fight_left",
			["value"] = {
				["const"] = {
					["val"] = "3s",
				},
			},
		},
		{
			["name"] = "bite_minimum_cp_without_blood_frenzy",
			["value"] = {
				["const"] = {
					["val"] = "5",
				},
			},
		},
		{
			["name"] = "bite_minimum_cp_with_blood_frenzy",
			["value"] = {
				["const"] = {
					["val"] = "4",
				},
			},
		},
		{
			["name"] = "bite_energy_target",
			["value"] = {
				["const"] = {
					["val"] = "75",
				},
			},
		},
		{
			["name"] = "bite_energy_target_with_one_blood_frenzy_point",
			["value"] = {
				["const"] = {
					["val"] = "85",
				},
			},
		},
		{
			["name"] = "bite_energy_target_with_two_blood_frenzy_points",
			["value"] = {
				["const"] = {
					["val"] = "65",
				},
			},
		},
		{
			["name"] = "reduced_bite_energy_target",
			["value"] = {
				["const"] = {
					["val"] = "60",
				},
			},
		},
		{
			["name"] = "bite_energy_target_with_clearcasting",
			["value"] = {
				["const"] = {
					["val"] = "45",
				},
			},
		},
		{
			["name"] = "bite_minimum_rip_remaining_without_blood_frenzy",
			["value"] = {
				["const"] = {
					["val"] = "4s",
				},
			},
		},
		{
			["name"] = "bite_minimum_rip_remaining_with_blood_frenzy",
			["value"] = {
				["const"] = {
					["val"] = "4s",
				},
			},
		},
		{
			["name"] = "short_fight_claw_bite_minimum_rip_remaining",
			["value"] = {
				["const"] = {
					["val"] = "2s",
				},
			},
		},
		{
			["name"] = "short_fight_claw_bite_duration_ceiling",
			["value"] = {
				["const"] = {
					["val"] = "60s",
				},
			},
		},
		{
			["name"] = "paid_builder_energy_threshold",
			["value"] = {
				["const"] = {
					["val"] = "60",
				},
			},
		},
		{
			["name"] = "ferocity_paid_builder_energy_threshold",
			["value"] = {
				["const"] = {
					["val"] = "65",
				},
			},
		},
		{
			["name"] = "howling_paid_builder_energy_threshold",
			["value"] = {
				["const"] = {
					["val"] = "70",
				},
			},
		},
		{
			["name"] = "paid_builder_pooling_cp",
			["value"] = {
				["const"] = {
					["val"] = "4",
				},
			},
		},
		{
			["name"] = "fight_end_bite_cp",
			["value"] = {
				["const"] = {
					["val"] = "5",
				},
			},
		},
		{
			["name"] = "ravage_approach_without_clearcasting",
			["value"] = {
				["const"] = {
					["val"] = "10",
				},
			},
		},
		{
			["name"] = "ravage_approach_with_clearcasting",
			["value"] = {
				["const"] = {
					["val"] = "30",
				},
			},
		},
		{
			["name"] = "bleed_immune_bite_cp",
			["value"] = {
				["const"] = {
					["val"] = "5",
				},
			},
		},
		{
			["name"] = "bleed_immune_bite_energy",
			["value"] = {
				["const"] = {
					["val"] = "95",
				},
			},
		},
		{
			["name"] = "low_mana_threshold",
			["value"] = {
				["const"] = {
					["val"] = "1400",
				},
			},
		},
		{
			["name"] = "mana_cooldown_minimum_fight_left",
			["value"] = {
				["const"] = {
					["val"] = "15s",
				},
			},
		},
		{
			["name"] = "shifting_power_ready",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["auraIsActive"] = {
								["auraId"] = {
									["spellId"] = 768,
								},
							},
						},
						{
							["spellCanCast"] = {
								["spellId"] = {
									["spellId"] = 1322605,
								},
							},
						},
						{
							["or"] = {
								["vals"] = {
									{
										["and"] = {
											["vals"] = {
												{
													["cmp"] = {
														["op"] = "OpLe",
														["lhs"] = {
															["currentEnergy"] = {},
														},
														["rhs"] = {
															["variableRef"] = {
																["name"] = "howling_shifting_power_energy_ceiling",
															},
														},
													},
												},
												{
													["variableRef"] = {
														["name"] = "howling_hybrid_in_a_longer_fight",
													},
												},
											},
										},
									},
									{
										["and"] = {
											["vals"] = {
												{
													["cmp"] = {
														["op"] = "OpLe",
														["lhs"] = {
															["currentEnergy"] = {},
														},
														["rhs"] = {
															["variableRef"] = {
																["name"] = "shifting_power_energy_ceiling",
															},
														},
													},
												},
												{
													["not"] = {
														["val"] = {
															["variableRef"] = {
																["name"] = "howling_hybrid_in_a_longer_fight",
															},
														},
													},
												},
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "rake_due",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["not"] = {
								["val"] = {
									["targetIsMobType"] = {},
								},
							},
						},
						{
							["auraIsInactive"] = {
								["auraId"] = {
									["spellId"] = 9904,
								},
								["sourceUnit"] = {
									["type"] = "CurrentTarget",
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpGt",
								["lhs"] = {
									["remainingTime"] = {},
								},
								["rhs"] = {
									["variableRef"] = {
										["name"] = "rake_minimum_fight_left",
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "rip_due",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["not"] = {
								["val"] = {
									["targetIsMobType"] = {},
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["currentComboPoints"] = {},
								},
								["rhs"] = {
									["variableRef"] = {
										["name"] = "rip_target_cp",
									},
								},
							},
						},
						{
							["or"] = {
								["vals"] = {
									{
										["and"] = {
											["vals"] = {
												{
													["cmp"] = {
														["op"] = "OpGe",
														["lhs"] = {
															["talentRank"] = {
																["talentId"] = {
																	["spellId"] = 16958,
																},
															},
														},
														["rhs"] = {
															["const"] = {
																["val"] = "2",
															},
														},
													},
												},
												{
													["not"] = {
														["val"] = {
															["talentIsKnown"] = {
																["talentId"] = {
																	["spellId"] = 1322605,
																},
															},
														},
													},
												},
											},
										},
									},
									{
										["cmp"] = {
											["op"] = "OpGe",
											["lhs"] = {
												["currentComboPoints"] = {},
											},
											["rhs"] = {
												["variableRef"] = {
													["name"] = "preferred_rip_cp",
												},
											},
										},
									},
									{
										["not"] = {
											["val"] = {
												["variableRef"] = {
													["name"] = "one_more_builder_funds_next_global_rip",
												},
											},
										},
									},
								},
							},
						},
						{
							["auraIsInactive"] = {
								["auraId"] = {
									["spellId"] = 9896,
								},
								["sourceUnit"] = {
									["type"] = "CurrentTarget",
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["remainingTime"] = {},
								},
								["rhs"] = {
									["variableRef"] = {
										["name"] = "rip_minimum_fight_left",
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "final_global_bite",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["auraIsActive"] = {
								["auraId"] = {
									["spellId"] = 768,
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpLe",
								["lhs"] = {
									["remainingTime"] = {},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "1s",
									},
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["currentComboPoints"] = {},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "2",
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "ready_to_return_to_the_main_weapon",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["const"] = {
								["val"] = "false",
							},
						},
						{
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["currentTime"] = {},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "30s",
									},
								},
							},
						},
						{
							["not"] = {
								["val"] = {
									["auraIsActive"] = {
										["auraId"] = {
											["spellId"] = 13494,
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "ready_to_activate_mcp",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["not"] = {
								["val"] = {
									["auraIsActive"] = {
										["auraId"] = {
											["spellId"] = 9913,
										},
									},
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpLe",
								["lhs"] = {
									["unitDistance"] = {},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "5",
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "mana_potion_fits_and_is_needed",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["spellIsKnown"] = {
								["spellId"] = {
									["itemId"] = 0,
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpLe",
								["lhs"] = {
									["gcdTimeToReady"] = {},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "0s",
									},
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpLe",
								["lhs"] = {
									["spellTimeToReady"] = {
										["spellId"] = {
											["itemId"] = 0,
										},
									},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "0s",
									},
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["math"] = {
										["op"] = "OpSub",
										["lhs"] = {
											["maxMana"] = {},
										},
										["rhs"] = {
											["currentMana"] = {},
										},
									},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "2250",
									},
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpLt",
								["lhs"] = {
									["currentMana"] = {},
								},
								["rhs"] = {
									["variableRef"] = {
										["name"] = "low_mana_threshold",
									},
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["remainingTime"] = {},
								},
								["rhs"] = {
									["variableRef"] = {
										["name"] = "mana_cooldown_minimum_fight_left",
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "tea_is_selected_and_energy_is_low",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["spellIsKnown"] = {
								["spellId"] = {
									["itemId"] = 0,
								},
							},
						},
						{
							["auraIsActive"] = {
								["auraId"] = {
									["spellId"] = 768,
								},
							},
						},
						{
							["or"] = {
								["vals"] = {
									{
										["const"] = {
											["val"] = "false",
										},
									},
									{
										["const"] = {
											["val"] = "false",
										},
									},
									{
										["const"] = {
											["val"] = "false",
										},
									},
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpLe",
								["lhs"] = {
									["currentEnergy"] = {},
								},
								["rhs"] = {
									["variableRef"] = {
										["name"] = "tea_energy_ceiling",
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "rune_can_restore_mana_after_tea",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["cmp"] = {
								["op"] = "OpGt",
								["lhs"] = {
									["spellTimeToReady"] = {
										["spellId"] = {
											["itemId"] = 0,
										},
									},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "0s",
									},
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["math"] = {
										["op"] = "OpSub",
										["lhs"] = {
											["maxMana"] = {},
										},
										["rhs"] = {
											["currentMana"] = {},
										},
									},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "1500",
									},
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpGt",
								["lhs"] = {
									["const"] = {
										["val"] = "99999",
									},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "2000",
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "demonic_rune_can_restore_mana_after_tea",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["spellIsKnown"] = {
								["spellId"] = {
									["itemId"] = 0,
								},
							},
						},
						{
							["const"] = {
								["val"] = "false",
							},
						},
						{
							["variableRef"] = {
								["name"] = "rune_can_restore_mana_after_tea",
							},
						},
					},
				},
			},
		},
		{
			["name"] = "dark_rune_can_restore_mana_after_tea",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["spellIsKnown"] = {
								["spellId"] = {
									["itemId"] = 0,
								},
							},
						},
						{
							["const"] = {
								["val"] = "false",
							},
						},
						{
							["variableRef"] = {
								["name"] = "rune_can_restore_mana_after_tea",
							},
						},
					},
				},
			},
		},
		{
			["name"] = "fight_end_bite_is_worthwhile",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["auraIsActive"] = {
								["auraId"] = {
									["spellId"] = 768,
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["currentComboPoints"] = {},
								},
								["rhs"] = {
									["variableRef"] = {
										["name"] = "fight_end_bite_cp",
									},
								},
							},
						},
						{
							["or"] = {
								["vals"] = {
									{
										["talentIsKnown"] = {
											["talentId"] = {
												["spellId"] = 1328613,
											},
										},
									},
									{
										["cmp"] = {
											["op"] = "OpLe",
											["lhs"] = {
												["currentEnergy"] = {},
											},
											["rhs"] = {
												["const"] = {
													["val"] = "55",
												},
											},
										},
									},
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpLt",
								["lhs"] = {
									["remainingTime"] = {},
								},
								["rhs"] = {
									["variableRef"] = {
										["name"] = "rip_minimum_fight_left",
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "claw_can_replace_shred",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["not"] = {
								["val"] = {
									["variableRef"] = {
										["name"] = "pool_combo_points_for_a_bleed_immune_bite",
									},
								},
							},
						},
						{
							["auraIsActive"] = {
								["auraId"] = {
									["spellId"] = 768,
								},
							},
						},
						{
							["not"] = {
								["val"] = {
									["spellCanCast"] = {
										["spellId"] = {
											["spellId"] = 9830,
										},
									},
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["currentEnergy"] = {},
								},
								["rhs"] = {
									["spellCurrentCost"] = {
										["spellId"] = {
											["spellId"] = 9830,
										},
									},
								},
							},
						},
						{
							["or"] = {
								["vals"] = {
									{
										["auraIsActive"] = {
											["auraId"] = {
												["spellId"] = 16870,
											},
										},
									},
									{
										["not"] = {
											["val"] = {
												["and"] = {
													["vals"] = {
														{
															["variableRef"] = {
																["name"] = "bite_combo_points_and_rip_window",
															},
														},
														{
															["not"] = {
																["val"] = {
																	["variableRef"] = {
																		["name"] = "bite_energy_is_funded",
																	},
																},
															},
														},
													},
												},
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "innervate_can_restore_needed_mana",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["auraIsActive"] = {
								["auraId"] = {
									["spellId"] = 768,
								},
							},
						},
						{
							["spellIsReady"] = {
								["spellId"] = {
									["spellId"] = 29166,
								},
							},
						},
						{
							["or"] = {
								["vals"] = {
									{
										["not"] = {
											["val"] = {
												["auraIsKnown"] = {
													["auraId"] = {
														["spellId"] = 1270842,
													},
												},
											},
										},
									},
									{
										["not"] = {
											["val"] = {
												["auraIsActive"] = {
													["auraId"] = {
														["spellId"] = 1270842,
													},
												},
											},
										},
									},
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpLt",
								["lhs"] = {
									["currentMana"] = {},
								},
								["rhs"] = {
									["variableRef"] = {
										["name"] = "low_mana_threshold",
									},
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpLe",
								["lhs"] = {
									["gcdTimeToReady"] = {},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "0s",
									},
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpLe",
								["lhs"] = {
									["currentEnergy"] = {},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "30",
									},
								},
							},
						},
						{
							["not"] = {
								["val"] = {
									["auraIsActive"] = {
										["auraId"] = {
											["spellId"] = 16870,
										},
									},
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["remainingTime"] = {},
								},
								["rhs"] = {
									["variableRef"] = {
										["name"] = "mana_cooldown_minimum_fight_left",
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "ravage_opener_fits_the_approach",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["auraIsKnown"] = {
								["auraId"] = {
									["spellId"] = 9907,
									["tag"] = -1,
								},
								["sourceUnit"] = {
									["type"] = "CurrentTarget",
								},
							},
						},
						{
							["auraIsActive"] = {
								["auraId"] = {
									["spellId"] = 9907,
									["tag"] = -1,
								},
								["sourceUnit"] = {
									["type"] = "CurrentTarget",
								},
							},
						},
						{
							["or"] = {
								["vals"] = {
									{
										["and"] = {
											["vals"] = {
												{
													["auraIsActive"] = {
														["auraId"] = {
															["spellId"] = 16870,
														},
													},
												},
												{
													["cmp"] = {
														["op"] = "OpLe",
														["lhs"] = {
															["unitDistance"] = {},
														},
														["rhs"] = {
															["variableRef"] = {
																["name"] = "ravage_approach_with_clearcasting",
															},
														},
													},
												},
											},
										},
									},
									{
										["and"] = {
											["vals"] = {
												{
													["not"] = {
														["val"] = {
															["auraIsActive"] = {
																["auraId"] = {
																	["spellId"] = 16870,
																},
															},
														},
													},
												},
												{
													["cmp"] = {
														["op"] = "OpLe",
														["lhs"] = {
															["unitDistance"] = {},
														},
														["rhs"] = {
															["variableRef"] = {
																["name"] = "ravage_approach_without_clearcasting",
															},
														},
													},
												},
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "drop_prowl_for_this_opener",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["auraIsActive"] = {
								["auraId"] = {
									["spellId"] = 9913,
								},
							},
						},
						{
							["or"] = {
								["vals"] = {
									{
										["not"] = {
											["val"] = {
												["variableRef"] = {
													["name"] = "ravage_opener_fits_the_approach",
												},
											},
										},
									},
									{
										["and"] = {
											["vals"] = {
												{
													["cmp"] = {
														["op"] = "OpLe",
														["lhs"] = {
															["unitDistance"] = {},
														},
														["rhs"] = {
															["const"] = {
																["val"] = "5",
															},
														},
													},
												},
												{
													["not"] = {
														["val"] = {
															["spellCanCast"] = {
																["spellId"] = {
																	["spellId"] = 9867,
																},
															},
														},
													},
												},
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "one_more_builder_funds_next_global_rip",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["remainingTime"] = {},
								},
								["rhs"] = {
									["math"] = {
										["op"] = "OpAdd",
										["lhs"] = {
											["variableRef"] = {
												["name"] = "rip_minimum_fight_left",
											},
										},
										["rhs"] = {
											["const"] = {
												["val"] = "1s",
											},
										},
									},
								},
							},
						},
						{
							["or"] = {
								["vals"] = {
									{
										["and"] = {
											["vals"] = {
												{
													["talentIsKnown"] = {
														["talentId"] = {
															["spellId"] = 16966,
														},
													},
												},
												{
													["spellCanCast"] = {
														["spellId"] = {
															["spellId"] = 9830,
														},
													},
												},
												{
													["cmp"] = {
														["op"] = "OpGe",
														["lhs"] = {
															["math"] = {
																["op"] = "OpAdd",
																["lhs"] = {
																	["currentEnergy"] = {},
																},
																["rhs"] = {
																	["const"] = {
																		["val"] = "10",
																	},
																},
															},
														},
														["rhs"] = {
															["math"] = {
																["op"] = "OpAdd",
																["lhs"] = {
																	["spellCurrentCost"] = {
																		["spellId"] = {
																			["spellId"] = 9830,
																		},
																	},
																},
																["rhs"] = {
																	["spellCurrentCost"] = {
																		["spellId"] = {
																			["spellId"] = 9896,
																		},
																	},
																},
															},
														},
													},
												},
											},
										},
									},
									{
										["and"] = {
											["vals"] = {
												{
													["not"] = {
														["val"] = {
															["talentIsKnown"] = {
																["talentId"] = {
																	["spellId"] = 16966,
																},
															},
														},
													},
												},
												{
													["spellCanCast"] = {
														["spellId"] = {
															["spellId"] = 9850,
														},
													},
												},
												{
													["cmp"] = {
														["op"] = "OpGe",
														["lhs"] = {
															["math"] = {
																["op"] = "OpAdd",
																["lhs"] = {
																	["currentEnergy"] = {},
																},
																["rhs"] = {
																	["const"] = {
																		["val"] = "10",
																	},
																},
															},
														},
														["rhs"] = {
															["math"] = {
																["op"] = "OpAdd",
																["lhs"] = {
																	["spellCurrentCost"] = {
																		["spellId"] = {
																			["spellId"] = 9850,
																		},
																	},
																},
																["rhs"] = {
																	["spellCurrentCost"] = {
																		["spellId"] = {
																			["spellId"] = 9896,
																		},
																	},
																},
															},
														},
													},
												},
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "midfight_bite_is_worthwhile",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["variableRef"] = {
								["name"] = "bite_combo_points_and_rip_window",
							},
						},
						{
							["variableRef"] = {
								["name"] = "bite_energy_is_funded",
							},
						},
					},
				},
			},
		},
		{
			["name"] = "bite_combo_points_and_rip_window",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["auraIsActive"] = {
								["auraId"] = {
									["spellId"] = 768,
								},
							},
						},
						{
							["talentIsKnown"] = {
								["talentId"] = {
									["spellId"] = 1328613,
								},
							},
						},
						{
							["or"] = {
								["vals"] = {
									{
										["and"] = {
											["vals"] = {
												{
													["talentIsKnown"] = {
														["talentId"] = {
															["spellId"] = 16958,
														},
													},
												},
												{
													["cmp"] = {
														["op"] = "OpGe",
														["lhs"] = {
															["currentComboPoints"] = {},
														},
														["rhs"] = {
															["variableRef"] = {
																["name"] = "bite_minimum_cp_with_blood_frenzy",
															},
														},
													},
												},
											},
										},
									},
									{
										["and"] = {
											["vals"] = {
												{
													["not"] = {
														["val"] = {
															["talentIsKnown"] = {
																["talentId"] = {
																	["spellId"] = 16958,
																},
															},
														},
													},
												},
												{
													["cmp"] = {
														["op"] = "OpGe",
														["lhs"] = {
															["currentComboPoints"] = {},
														},
														["rhs"] = {
															["variableRef"] = {
																["name"] = "bite_minimum_cp_without_blood_frenzy",
															},
														},
													},
												},
											},
										},
									},
								},
							},
						},
						{
							["or"] = {
								["vals"] = {
									{
										["and"] = {
											["vals"] = {
												{
													["talentIsKnown"] = {
														["talentId"] = {
															["spellId"] = 16958,
														},
													},
												},
												{
													["cmp"] = {
														["op"] = "OpGe",
														["lhs"] = {
															["dotRemainingTime"] = {
																["spellId"] = {
																	["spellId"] = 9896,
																},
															},
														},
														["rhs"] = {
															["variableRef"] = {
																["name"] = "bite_minimum_rip_remaining_with_blood_frenzy",
															},
														},
													},
												},
											},
										},
									},
									{
										["and"] = {
											["vals"] = {
												{
													["not"] = {
														["val"] = {
															["talentIsKnown"] = {
																["talentId"] = {
																	["spellId"] = 16958,
																},
															},
														},
													},
												},
												{
													["or"] = {
														["vals"] = {
															{
																["and"] = {
																	["vals"] = {
																		{
																			["variableRef"] = {
																				["name"] = "use_the_short_claw_bite_window",
																			},
																		},
																		{
																			["cmp"] = {
																				["op"] = "OpGe",
																				["lhs"] = {
																					["dotRemainingTime"] = {
																						["spellId"] = {
																							["spellId"] = 9896,
																						},
																					},
																				},
																				["rhs"] = {
																					["variableRef"] = {
																						["name"] = "short_fight_claw_bite_minimum_rip_remaining",
																					},
																				},
																			},
																		},
																	},
																},
															},
															{
																["and"] = {
																	["vals"] = {
																		{
																			["not"] = {
																				["val"] = {
																					["variableRef"] = {
																						["name"] = "use_the_short_claw_bite_window",
																					},
																				},
																			},
																		},
																		{
																			["cmp"] = {
																				["op"] = "OpGe",
																				["lhs"] = {
																					["dotRemainingTime"] = {
																						["spellId"] = {
																							["spellId"] = 9896,
																						},
																					},
																				},
																				["rhs"] = {
																					["variableRef"] = {
																						["name"] = "bite_minimum_rip_remaining_without_blood_frenzy",
																					},
																				},
																			},
																		},
																	},
																},
															},
														},
													},
												},
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "paid_builder_fits_the_energy_pool",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["not"] = {
								["val"] = {
									["variableRef"] = {
										["name"] = "pool_combo_points_for_a_bleed_immune_bite",
									},
								},
							},
						},
						{
							["not"] = {
								["val"] = {
									["and"] = {
										["vals"] = {
											{
												["variableRef"] = {
													["name"] = "bite_combo_points_and_rip_window",
												},
											},
											{
												["not"] = {
													["val"] = {
														["variableRef"] = {
															["name"] = "bite_energy_is_funded",
														},
													},
												},
											},
										},
									},
								},
							},
						},
						{
							["or"] = {
								["vals"] = {
									{
										["cmp"] = {
											["op"] = "OpLt",
											["lhs"] = {
												["currentComboPoints"] = {},
											},
											["rhs"] = {
												["variableRef"] = {
													["name"] = "paid_builder_pooling_cp",
												},
											},
										},
									},
									{
										["or"] = {
											["vals"] = {
												{
													["and"] = {
														["vals"] = {
															{
																["cmp"] = {
																	["op"] = "OpGe",
																	["lhs"] = {
																		["currentEnergy"] = {},
																	},
																	["rhs"] = {
																		["variableRef"] = {
																			["name"] = "paid_builder_energy_threshold",
																		},
																	},
																},
															},
															{
																["not"] = {
																	["val"] = {
																		["variableRef"] = {
																			["name"] = "use_ferocity_hybrid_tuning",
																		},
																	},
																},
															},
															{
																["not"] = {
																	["val"] = {
																		["variableRef"] = {
																			["name"] = "howling_hybrid_in_a_longer_fight",
																		},
																	},
																},
															},
														},
													},
												},
												{
													["and"] = {
														["vals"] = {
															{
																["cmp"] = {
																	["op"] = "OpGe",
																	["lhs"] = {
																		["currentEnergy"] = {},
																	},
																	["rhs"] = {
																		["variableRef"] = {
																			["name"] = "ferocity_paid_builder_energy_threshold",
																		},
																	},
																},
															},
															{
																["variableRef"] = {
																	["name"] = "use_ferocity_hybrid_tuning",
																},
															},
														},
													},
												},
												{
													["and"] = {
														["vals"] = {
															{
																["cmp"] = {
																	["op"] = "OpGe",
																	["lhs"] = {
																		["currentEnergy"] = {},
																	},
																	["rhs"] = {
																		["variableRef"] = {
																			["name"] = "howling_paid_builder_energy_threshold",
																		},
																	},
																},
															},
															{
																["variableRef"] = {
																	["name"] = "howling_hybrid_in_a_longer_fight",
																},
															},
														},
													},
												},
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "use_ferocity_hybrid_tuning",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["not"] = {
								["val"] = {
									["talentIsKnown"] = {
										["talentId"] = {
											["spellId"] = 16958,
										},
									},
								},
							},
						},
						{
							["not"] = {
								["val"] = {
									["talentIsKnown"] = {
										["talentId"] = {
											["spellId"] = 16966,
										},
									},
								},
							},
						},
						{
							["talentIsKnown"] = {
								["talentId"] = {
									["spellId"] = 1328613,
								},
							},
						},
						{
							["talentIsKnown"] = {
								["talentId"] = {
									["spellId"] = 1322605,
								},
							},
						},
						{
							["auraIsKnown"] = {
								["auraId"] = {
									["spellId"] = 27851,
								},
							},
						},
						{
							["auraIsActive"] = {
								["auraId"] = {
									["spellId"] = 27851,
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "howling_hybrid_in_a_longer_fight",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["not"] = {
								["val"] = {
									["talentIsKnown"] = {
										["talentId"] = {
											["spellId"] = 16966,
										},
									},
								},
							},
						},
						{
							["not"] = {
								["val"] = {
									["talentIsKnown"] = {
										["talentId"] = {
											["spellId"] = 16958,
										},
									},
								},
							},
						},
						{
							["talentIsKnown"] = {
								["talentId"] = {
									["spellId"] = 1322605,
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpLt",
								["lhs"] = {
									["spellFullCooldown"] = {
										["spellId"] = {
											["spellId"] = 1322605,
										},
									},
								},
								["rhs"] = {
									["variableRef"] = {
										["name"] = "howling_shifting_power_cooldown_cutoff",
									},
								},
							},
						},
						{
							["not"] = {
								["val"] = {
									["variableRef"] = {
										["name"] = "use_the_short_claw_bite_window",
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "use_the_short_claw_bite_window",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["not"] = {
								["val"] = {
									["talentIsKnown"] = {
										["talentId"] = {
											["spellId"] = 16966,
										},
									},
								},
							},
						},
						{
							["not"] = {
								["val"] = {
									["variableRef"] = {
										["name"] = "use_ferocity_hybrid_tuning",
									},
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpLe",
								["lhs"] = {
									["math"] = {
										["op"] = "OpAdd",
										["lhs"] = {
											["currentTime"] = {},
										},
										["rhs"] = {
											["remainingTime"] = {},
										},
									},
								},
								["rhs"] = {
									["variableRef"] = {
										["name"] = "short_fight_claw_bite_duration_ceiling",
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "bite_energy_is_funded",
			["value"] = {
				["or"] = {
					["vals"] = {
						{
							["and"] = {
								["vals"] = {
									{
										["auraIsActive"] = {
											["auraId"] = {
												["spellId"] = 16870,
											},
										},
									},
									{
										["cmp"] = {
											["op"] = "OpGe",
											["lhs"] = {
												["currentEnergy"] = {},
											},
											["rhs"] = {
												["variableRef"] = {
													["name"] = "bite_energy_target_with_clearcasting",
												},
											},
										},
									},
								},
							},
						},
						{
							["and"] = {
								["vals"] = {
									{
										["not"] = {
											["val"] = {
												["auraIsActive"] = {
													["auraId"] = {
														["spellId"] = 16870,
													},
												},
											},
										},
									},
									{
										["or"] = {
											["vals"] = {
												{
													["or"] = {
														["vals"] = {
															{
																["and"] = {
																	["vals"] = {
																		{
																			["not"] = {
																				["val"] = {
																					["talentIsKnown"] = {
																						["talentId"] = {
																							["spellId"] = 16958,
																						},
																					},
																				},
																			},
																		},
																		{
																			["cmp"] = {
																				["op"] = "OpGe",
																				["lhs"] = {
																					["currentEnergy"] = {},
																				},
																				["rhs"] = {
																					["variableRef"] = {
																						["name"] = "bite_energy_target",
																					},
																				},
																			},
																		},
																	},
																},
															},
															{
																["and"] = {
																	["vals"] = {
																		{
																			["cmp"] = {
																				["op"] = "OpEq",
																				["lhs"] = {
																					["talentRank"] = {
																						["talentId"] = {
																							["spellId"] = 16958,
																						},
																					},
																				},
																				["rhs"] = {
																					["const"] = {
																						["val"] = "1",
																					},
																				},
																			},
																		},
																		{
																			["cmp"] = {
																				["op"] = "OpGe",
																				["lhs"] = {
																					["currentEnergy"] = {},
																				},
																				["rhs"] = {
																					["variableRef"] = {
																						["name"] = "bite_energy_target_with_one_blood_frenzy_point",
																					},
																				},
																			},
																		},
																	},
																},
															},
															{
																["and"] = {
																	["vals"] = {
																		{
																			["cmp"] = {
																				["op"] = "OpGe",
																				["lhs"] = {
																					["talentRank"] = {
																						["talentId"] = {
																							["spellId"] = 16958,
																						},
																					},
																				},
																				["rhs"] = {
																					["const"] = {
																						["val"] = "2",
																					},
																				},
																			},
																		},
																		{
																			["cmp"] = {
																				["op"] = "OpGe",
																				["lhs"] = {
																					["currentEnergy"] = {},
																				},
																				["rhs"] = {
																					["variableRef"] = {
																						["name"] = "bite_energy_target_with_two_blood_frenzy_points",
																					},
																				},
																			},
																		},
																	},
																},
															},
														},
													},
												},
												{
													["and"] = {
														["vals"] = {
															{
																["or"] = {
																	["vals"] = {
																		{
																			["cmp"] = {
																				["op"] = "OpGe",
																				["lhs"] = {
																					["currentComboPoints"] = {},
																				},
																				["rhs"] = {
																					["const"] = {
																						["val"] = "5",
																					},
																				},
																			},
																		},
																		{
																			["and"] = {
																				["vals"] = {
																					{
																						["cmp"] = {
																							["op"] = "OpGe",
																							["lhs"] = {
																								["talentRank"] = {
																									["talentId"] = {
																										["spellId"] = 16958,
																									},
																								},
																							},
																							["rhs"] = {
																								["const"] = {
																									["val"] = "2",
																								},
																							},
																						},
																					},
																					{
																						["not"] = {
																							["val"] = {
																								["talentIsKnown"] = {
																									["talentId"] = {
																										["spellId"] = 16966,
																									},
																								},
																							},
																						},
																					},
																				},
																			},
																		},
																	},
																},
															},
															{
																["cmp"] = {
																	["op"] = "OpGe",
																	["lhs"] = {
																		["currentEnergy"] = {},
																	},
																	["rhs"] = {
																		["variableRef"] = {
																			["name"] = "reduced_bite_energy_target",
																		},
																	},
																},
															},
														},
													},
												},
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "pool_combo_points_for_a_bleed_immune_bite",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["targetIsMobType"] = {},
						},
						{
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["currentComboPoints"] = {},
								},
								["rhs"] = {
									["variableRef"] = {
										["name"] = "bleed_immune_bite_cp",
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "bleed_immune_bite_is_ready",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["auraIsActive"] = {
								["auraId"] = {
									["spellId"] = 768,
								},
							},
						},
						{
							["targetIsMobType"] = {},
						},
						{
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["currentComboPoints"] = {},
								},
								["rhs"] = {
									["variableRef"] = {
										["name"] = "bleed_immune_bite_cp",
									},
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["currentEnergy"] = {},
								},
								["rhs"] = {
									["variableRef"] = {
										["name"] = "bleed_immune_bite_energy",
									},
								},
							},
						},
					},
				},
			},
		},
	},
}

-- ui/specs/druid/feralbear/apls/adaptive.apl.siml
ns.lists.bear = {
	["priorityList"] = {
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 16979,
					},
				},
				["condition"] = {
					["cmp"] = {
						["op"] = "OpGt",
						["lhs"] = {
							["unitDistance"] = {},
						},
						["rhs"] = {
							["const"] = {
								["val"] = "5",
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["itemId"] = 0,
					},
				},
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["spellIsKnown"] = {
									["spellId"] = {
										["itemId"] = 0,
									},
								},
							},
							{
								["cmp"] = {
									["op"] = "OpLe",
									["lhs"] = {
										["unitDistance"] = {},
									},
									["rhs"] = {
										["const"] = {
											["val"] = "5",
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 22812,
					},
				},
				["condition"] = {
					["cmp"] = {
						["op"] = "OpLe",
						["lhs"] = {
							["currentHealthPercent"] = {},
						},
						["rhs"] = {
							["variableRef"] = {
								["name"] = "barkskin_health_threshold",
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["groupReference"] = {
					["groupName"] = "Reactive defensive trinkets",
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 1259799,
					},
				},
				["condition"] = {
					["spellIsKnown"] = {
						["spellId"] = {
							["spellId"] = 1259799,
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["itemId"] = 0,
					},
				},
				["condition"] = {
					["spellIsKnown"] = {
						["spellId"] = {
							["itemId"] = 0,
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["itemId"] = 0,
					},
				},
				["condition"] = {
					["spellIsKnown"] = {
						["spellId"] = {
							["itemId"] = 0,
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["itemId"] = 0,
					},
				},
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["spellIsKnown"] = {
									["spellId"] = {
										["itemId"] = 0,
									},
								},
							},
							{
								["not"] = {
									["val"] = {
										["spellIsKnown"] = {
											["spellId"] = {
												["itemId"] = 0,
											},
										},
									},
								},
							},
							{
								["cmp"] = {
									["op"] = "OpLt",
									["lhs"] = {
										["currentRage"] = {},
									},
									["rhs"] = {
										["const"] = {
											["val"] = "20",
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["itemId"] = 0,
					},
				},
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["spellIsKnown"] = {
									["spellId"] = {
										["itemId"] = 0,
									},
								},
							},
							{
								["const"] = {
									["val"] = "false",
								},
							},
							{
								["cmp"] = {
									["op"] = "OpLe",
									["lhs"] = {
										["currentHealthPercent"] = {},
									},
									["rhs"] = {
										["variableRef"] = {
											["name"] = "healthstone_health_threshold",
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["groupReference"] = {
					["groupName"] = "Optional on-use items",
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 22842,
					},
				},
				["condition"] = {
					["cmp"] = {
						["op"] = "OpLe",
						["lhs"] = {
							["currentHealthPercent"] = {},
						},
						["rhs"] = {
							["const"] = {
								["val"] = "28%",
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 9907,
					},
				},
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["spellIsKnown"] = {
									["spellId"] = {
										["spellId"] = 9907,
									},
								},
							},
							{
								["auraShouldRefresh"] = {
									["auraId"] = {
										["spellId"] = 9907,
									},
									["sourceUnit"] = {
										["type"] = "CurrentTarget",
									},
									["maxOverlap"] = {
										["const"] = {
											["val"] = "0s",
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 9898,
					},
				},
				["condition"] = {
					["not"] = {
						["val"] = {
							["variableRef"] = {
								["name"] = "attack_power_reduction_is_covered",
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 1238070,
					},
				},
				["condition"] = {
					["spellIsKnown"] = {
						["spellId"] = {
							["spellId"] = 1238070,
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 1235827,
					},
				},
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["cmp"] = {
									["op"] = "OpGe",
									["lhs"] = {
										["numberTargets"] = {},
									},
									["rhs"] = {
										["const"] = {
											["val"] = "2",
										},
									},
								},
							},
							{
								["spellIsKnown"] = {
									["spellId"] = {
										["spellId"] = 1235827,
									},
								},
							},
							{
								["not"] = {
									["val"] = {
										["targetIsMobType"] = {},
									},
								},
							},
							{
								["or"] = {
									["vals"] = {
										{
											["cmp"] = {
												["op"] = "OpLt",
												["lhs"] = {
													["auraNumStacks"] = {
														["auraId"] = {
															["spellId"] = 1235827,
														},
														["sourceUnit"] = {
															["type"] = "CurrentTarget",
														},
													},
												},
												["rhs"] = {
													["const"] = {
														["val"] = "5",
													},
												},
											},
										},
										{
											["cmp"] = {
												["op"] = "OpLt",
												["lhs"] = {
													["auraRemainingTime"] = {
														["auraId"] = {
															["spellId"] = 1235827,
														},
														["sourceUnit"] = {
															["type"] = "CurrentTarget",
														},
													},
												},
												["rhs"] = {
													["const"] = {
														["val"] = "7s",
													},
												},
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 9908,
					},
				},
				["condition"] = {
					["cmp"] = {
						["op"] = "OpGe",
						["lhs"] = {
							["numberTargets"] = {},
						},
						["rhs"] = {
							["const"] = {
								["val"] = "3",
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 1235827,
					},
				},
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["spellIsKnown"] = {
									["spellId"] = {
										["spellId"] = 1235827,
									},
								},
							},
							{
								["not"] = {
									["val"] = {
										["targetIsMobType"] = {},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 9908,
					},
				},
				["condition"] = {
					["or"] = {
						["vals"] = {
							{
								["not"] = {
									["val"] = {
										["spellIsKnown"] = {
											["spellId"] = {
												["spellId"] = 1235827,
											},
										},
									},
								},
							},
							{
								["and"] = {
									["vals"] = {
										{
											["targetIsMobType"] = {},
										},
										{
											["cmp"] = {
												["op"] = "OpGe",
												["lhs"] = {
													["currentRage"] = {},
												},
												["rhs"] = {
													["variableRef"] = {
														["name"] = "bleed_immune_swipe_minimum_rage",
													},
												},
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 9881,
					},
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "maul_leaves_rage_for_a_nearby_primal_bite",
					},
				},
			},
		},
	},
	["groups"] = {
		{
			["name"] = "Reactive defensive trinkets",
			["actions"] = {
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["itemId"] = 0,
							},
						},
						["condition"] = {
							["and"] = {
								["vals"] = {
									{
										["spellIsKnown"] = {
											["spellId"] = {
												["itemId"] = 0,
											},
										},
									},
									{
										["cmp"] = {
											["op"] = "OpLe",
											["lhs"] = {
												["currentHealthPercent"] = {},
											},
											["rhs"] = {
												["const"] = {
													["val"] = "40%",
												},
											},
										},
									},
									{
										["or"] = {
											["vals"] = {
												{
													["not"] = {
														["val"] = {
															["auraIsActive"] = {
																["auraId"] = {
																	["spellId"] = 22812,
																},
															},
														},
													},
												},
												{
													["cmp"] = {
														["op"] = "OpLe",
														["lhs"] = {
															["currentHealthPercent"] = {},
														},
														["rhs"] = {
															["const"] = {
																["val"] = "30%",
															},
														},
													},
												},
											},
										},
									},
								},
							},
						},
					},
				},
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["itemId"] = 0,
							},
						},
						["condition"] = {
							["and"] = {
								["vals"] = {
									{
										["spellIsKnown"] = {
											["spellId"] = {
												["itemId"] = 0,
											},
										},
									},
									{
										["cmp"] = {
											["op"] = "OpLe",
											["lhs"] = {
												["currentHealthPercent"] = {},
											},
											["rhs"] = {
												["const"] = {
													["val"] = "50%",
												},
											},
										},
									},
									{
										["or"] = {
											["vals"] = {
												{
													["not"] = {
														["val"] = {
															["auraIsActive"] = {
																["auraId"] = {
																	["spellId"] = 22812,
																},
															},
														},
													},
												},
												{
													["cmp"] = {
														["op"] = "OpLe",
														["lhs"] = {
															["currentHealthPercent"] = {},
														},
														["rhs"] = {
															["const"] = {
																["val"] = "30%",
															},
														},
													},
												},
											},
										},
									},
								},
							},
						},
					},
				},
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["itemId"] = 0,
							},
						},
						["condition"] = {
							["and"] = {
								["vals"] = {
									{
										["spellIsKnown"] = {
											["spellId"] = {
												["itemId"] = 0,
											},
										},
									},
									{
										["cmp"] = {
											["op"] = "OpLe",
											["lhs"] = {
												["currentHealthPercent"] = {},
											},
											["rhs"] = {
												["const"] = {
													["val"] = "50%",
												},
											},
										},
									},
									{
										["or"] = {
											["vals"] = {
												{
													["not"] = {
														["val"] = {
															["auraIsActive"] = {
																["auraId"] = {
																	["spellId"] = 22812,
																},
															},
														},
													},
												},
												{
													["cmp"] = {
														["op"] = "OpLe",
														["lhs"] = {
															["currentHealthPercent"] = {},
														},
														["rhs"] = {
															["const"] = {
																["val"] = "30%",
															},
														},
													},
												},
											},
										},
									},
								},
							},
						},
					},
				},
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["itemId"] = 0,
							},
						},
						["condition"] = {
							["and"] = {
								["vals"] = {
									{
										["spellIsKnown"] = {
											["spellId"] = {
												["itemId"] = 0,
											},
										},
									},
									{
										["cmp"] = {
											["op"] = "OpLe",
											["lhs"] = {
												["currentHealthPercent"] = {},
											},
											["rhs"] = {
												["const"] = {
													["val"] = "20%",
												},
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
	},
	["valueVariables"] = {
		{
			["name"] = "healthstone_health_threshold",
			["value"] = {
				["const"] = {
					["val"] = "30%",
				},
			},
		},
		{
			["name"] = "barkskin_health_threshold",
			["value"] = {
				["const"] = {
					["val"] = "60%",
				},
			},
		},
		{
			["name"] = "bleed_immune_swipe_minimum_rage",
			["value"] = {
				["const"] = {
					["val"] = "30",
				},
			},
		},
		{
			["name"] = "attack_power_reduction_is_covered",
			["value"] = {
				["or"] = {
					["vals"] = {
						{
							["not"] = {
								["val"] = {
									["auraShouldRefresh"] = {
										["auraId"] = {
											["spellId"] = 9898,
										},
										["sourceUnit"] = {
											["type"] = "CurrentTarget",
										},
										["maxOverlap"] = {
											["const"] = {
												["val"] = "0s",
											},
										},
									},
								},
							},
						},
						{
							["and"] = {
								["vals"] = {
									{
										["auraIsKnown"] = {
											["auraId"] = {
												["spellId"] = 440667,
												["tag"] = -1,
											},
											["sourceUnit"] = {
												["type"] = "CurrentTarget",
											},
										},
									},
									{
										["auraIsActive"] = {
											["auraId"] = {
												["spellId"] = 440667,
												["tag"] = -1,
											},
											["sourceUnit"] = {
												["type"] = "CurrentTarget",
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "ready_to_return_to_the_main_weapon",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["const"] = {
								["val"] = "false",
							},
						},
						{
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["currentTime"] = {},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "30s",
									},
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpLe",
								["lhs"] = {
									["autoTimeSinceLast"] = {
										["autoType"] = "MainHandAuto",
									},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "0.1s",
									},
								},
							},
						},
						{
							["not"] = {
								["val"] = {
									["auraIsActive"] = {
										["auraId"] = {
											["spellId"] = 13494,
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "maul_leaves_rage_for_a_nearby_primal_bite",
			["value"] = {
				["or"] = {
					["vals"] = {
						{
							["not"] = {
								["val"] = {
									["spellIsKnown"] = {
										["spellId"] = {
											["spellId"] = 1238070,
										},
									},
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpGt",
								["lhs"] = {
									["spellTimeToReady"] = {
										["spellId"] = {
											["spellId"] = 1238070,
										},
									},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "1.5s",
									},
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["math"] = {
										["op"] = "OpSub",
										["lhs"] = {
											["currentRage"] = {},
										},
										["rhs"] = {
											["spellCurrentCost"] = {
												["spellId"] = {
													["spellId"] = 9881,
													["tag"] = 1,
												},
											},
										},
									},
								},
								["rhs"] = {
									["spellCurrentCost"] = {
										["spellId"] = {
											["spellId"] = 1238070,
										},
									},
								},
							},
						},
					},
				},
			},
		},
	},
}

-- ui/specs/druid/balance/defaults.siml
ns.lists.balance = {
	["priorityList"] = {
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["itemId"] = 0,
					},
				},
				["condition"] = {
					["cmp"] = {
						["op"] = "OpLt",
						["lhs"] = {
							["currentManaPercent"] = {},
						},
						["rhs"] = {
							["const"] = {
								["val"] = "80%",
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["itemId"] = 0,
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["itemId"] = 0,
					},
				},
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["const"] = {
									["val"] = "false",
								},
							},
							{
								["cmp"] = {
									["op"] = "OpLt",
									["lhs"] = {
										["currentManaPercent"] = {},
									},
									["rhs"] = {
										["const"] = {
											["val"] = "70%",
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["itemId"] = 0,
					},
				},
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["const"] = {
									["val"] = "false",
								},
							},
							{
								["cmp"] = {
									["op"] = "OpLt",
									["lhs"] = {
										["currentManaPercent"] = {},
									},
									["rhs"] = {
										["const"] = {
											["val"] = "70%",
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["autocastOtherCooldowns"] = {},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 29166,
					},
				},
				["condition"] = {
					["cmp"] = {
						["op"] = "OpLt",
						["lhs"] = {
							["currentManaPercent"] = {},
						},
						["rhs"] = {
							["const"] = {
								["val"] = "40%",
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 17402,
					},
				},
				["condition"] = {
					["or"] = {
						["vals"] = {
							{
								["cmp"] = {
									["op"] = "OpGe",
									["lhs"] = {
										["numberTargets"] = {},
									},
									["rhs"] = {
										["const"] = {
											["val"] = "5",
										},
									},
								},
							},
							{
								["and"] = {
									["vals"] = {
										{
											["cmp"] = {
												["op"] = "OpEq",
												["lhs"] = {
													["numberTargets"] = {},
												},
												["rhs"] = {
													["const"] = {
														["val"] = "4",
													},
												},
											},
										},
										{
											["dotIsActiveOnAllTargets"] = {
												["spellId"] = {
													["spellId"] = 9835,
												},
											},
										},
										{
											["dotIsActiveOnAllTargets"] = {
												["spellId"] = {
													["spellId"] = 24977,
												},
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 9835,
					},
				},
				["condition"] = {
					["cmp"] = {
						["op"] = "OpLe",
						["lhs"] = {
							["remainingTime"] = {},
						},
						["rhs"] = {
							["const"] = {
								["val"] = "2.5s",
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 9835,
					},
				},
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["not"] = {
									["val"] = {
										["dotIsActive"] = {
											["spellId"] = {
												["spellId"] = 9835,
											},
										},
									},
								},
							},
							{
								["cmp"] = {
									["op"] = "OpGt",
									["lhs"] = {
										["remainingTime"] = {},
									},
									["rhs"] = {
										["const"] = {
											["val"] = "8s",
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 24977,
					},
				},
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["not"] = {
									["val"] = {
										["dotIsActive"] = {
											["spellId"] = {
												["spellId"] = 24977,
											},
										},
									},
								},
							},
							{
								["cmp"] = {
									["op"] = "OpGt",
									["lhs"] = {
										["remainingTime"] = {},
									},
									["rhs"] = {
										["const"] = {
											["val"] = "8s",
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 9876,
					},
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "eclipse_handler",
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 9912,
					},
				},
			},
		},
	},
	["groups"] = {
		{
			["name"] = "Read Leyline, then Wrath twice",
			["actions"] = {
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 1259705,
							},
						},
						["condition"] = {
							["spellIsKnown"] = {
								["spellId"] = {
									["spellId"] = 1259705,
								},
							},
						},
					},
				},
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 9912,
							},
						},
					},
				},
			},
		},
	},
	["valueVariables"] = {
		{
			["name"] = "wrath_flight",
			["value"] = {
				["spellTravelTime"] = {
					["spellId"] = {
						["spellId"] = 9912,
					},
				},
			},
		},
		{
			["name"] = "wrath_to_pull",
			["value"] = {
				["math"] = {
					["op"] = "OpAdd",
					["lhs"] = {
						["spellCastTime"] = {
							["spellId"] = {
								["spellId"] = 9912,
							},
						},
					},
					["rhs"] = {
						["variableRef"] = {
							["name"] = "wrath_flight",
						},
					},
				},
			},
		},
		{
			["name"] = "ley_to_wrath",
			["value"] = {
				["math"] = {
					["op"] = "OpAdd",
					["lhs"] = {
						["math"] = {
							["op"] = "OpAdd",
							["lhs"] = {
								["spellGcdHastedDuration"] = {
									["spellId"] = {
										["spellId"] = 9912,
									},
								},
							},
							["rhs"] = {
								["variableRef"] = {
									["name"] = "wrath_to_pull",
								},
							},
						},
					},
					["rhs"] = {
						["const"] = {
							["val"] = "50ms",
						},
					},
				},
			},
		},
		{
			["name"] = "eclipse_handler",
			["value"] = {
				["or"] = {
					["vals"] = {
						{
							["and"] = {
								["vals"] = {
									{
										["auraIsActive"] = {
											["auraId"] = {
												["spellId"] = 408248,
											},
										},
									},
									{
										["not"] = {
											["val"] = {
												["spellIsCasting"] = {
													["spellId"] = {
														["spellId"] = 9876,
													},
												},
											},
										},
									},
								},
							},
						},
						{
							["and"] = {
								["vals"] = {
									{
										["cmp"] = {
											["op"] = "OpGe",
											["lhs"] = {
												["auraNumStacks"] = {
													["auraId"] = {
														["spellId"] = 408248,
													},
												},
											},
											["rhs"] = {
												["const"] = {
													["val"] = "2",
												},
											},
										},
									},
									{
										["spellIsCasting"] = {
											["spellId"] = {
												["spellId"] = 9876,
											},
										},
									},
								},
							},
						},
						{
							["and"] = {
								["vals"] = {
									{
										["unsupported"] = {},
									},
									{
										["spellIsCasting"] = {
											["spellId"] = {
												["spellId"] = 9912,
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
	},
}
