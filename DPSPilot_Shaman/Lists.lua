-- Rotations of WoWSims Forever (MIT, see LICENSE-WoWSims.txt), commit 30d602a, unchanged.
-- Written by tools/build_lists.py: do not edit by hand.
local _, ns = ...
ns.lists = {}

-- ui/specs/shaman/elemental/defaults.siml
ns.lists.elemental = {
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
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 1325256,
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
								["val"] = "50%",
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["groupReference"] = {
					["groupName"] = "Recast Totems",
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
						["spellId"] = 16166,
					},
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "use_cooldowns",
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 20572,
					},
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "use_cooldowns",
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 20554,
					},
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "use_cooldowns",
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 10605,
					},
				},
				["condition"] = {
					["or"] = {
						["vals"] = {
							{
								["variableRef"] = {
									["name"] = "multi_target",
								},
							},
							{
								["not"] = {
									["val"] = {
										["auraIsActive"] = {
											["auraId"] = {
												["spellId"] = 16166,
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
						["spellId"] = 408345,
					},
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "multi_target",
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 10448,
					},
				},
				["condition"] = {
					["not"] = {
						["val"] = {
							["dotIsActive"] = {
								["spellId"] = {
									["spellId"] = 10448,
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
						["spellId"] = 10392,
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
								["val"] = "20%",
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
						["spellId"] = 15208,
					},
				},
			},
		},
	},
	["groups"] = {
		{
			["name"] = "Recast Totems",
			["actions"] = {
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 10442,
							},
						},
						["condition"] = {
							["cmp"] = {
								["op"] = "OpEq",
								["lhs"] = {
									["totemRemainingTime"] = {
										["totemType"] = "Earth",
										["spells"] = {
											{
												["spellId"] = 10442,
												["seconds"] = 120,
											},
											{
												["spellId"] = 10408,
												["seconds"] = 120,
											},
										},
									},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "0",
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
								["spellId"] = 10438,
							},
						},
						["condition"] = {
							["and"] = {
								["vals"] = {
									{
										["variableRef"] = {
											["name"] = "single_target",
										},
									},
									{
										["cmp"] = {
											["op"] = "OpEq",
											["lhs"] = {
												["totemRemainingTime"] = {
													["totemType"] = "Fire",
													["spells"] = {
														{
															["spellId"] = 10438,
															["seconds"] = 55,
														},
														{
															["spellId"] = 10587,
															["seconds"] = 20,
														},
														{
															["spellId"] = 16387,
															["seconds"] = 120,
														},
													},
												},
											},
											["rhs"] = {
												["const"] = {
													["val"] = "0",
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
								["spellId"] = 10587,
							},
						},
						["condition"] = {
							["and"] = {
								["vals"] = {
									{
										["variableRef"] = {
											["name"] = "multi_target",
										},
									},
									{
										["cmp"] = {
											["op"] = "OpEq",
											["lhs"] = {
												["totemRemainingTime"] = {
													["totemType"] = "Fire",
													["spells"] = {
														{
															["spellId"] = 10438,
															["seconds"] = 55,
														},
														{
															["spellId"] = 10587,
															["seconds"] = 20,
														},
														{
															["spellId"] = 16387,
															["seconds"] = 120,
														},
													},
												},
											},
											["rhs"] = {
												["const"] = {
													["val"] = "0",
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
								["spellId"] = 10497,
							},
						},
						["condition"] = {
							["cmp"] = {
								["op"] = "OpEq",
								["lhs"] = {
									["totemRemainingTime"] = {
										["totemType"] = "Water",
										["spells"] = {
											{
												["spellId"] = 10497,
												["seconds"] = 60,
											},
											{
												["spellId"] = 1325256,
												["seconds"] = 12,
											},
											{
												["spellId"] = 10463,
												["seconds"] = 60,
											},
										},
									},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "0",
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
								["spellId"] = 10614,
							},
						},
						["condition"] = {
							["cmp"] = {
								["op"] = "OpEq",
								["lhs"] = {
									["totemRemainingTime"] = {
										["totemType"] = "Air",
										["spells"] = {
											{
												["spellId"] = 10614,
												["seconds"] = 120,
											},
											{
												["spellId"] = 10627,
												["seconds"] = 120,
											},
										},
									},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "0",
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
			["name"] = "single_target",
			["value"] = {
				["cmp"] = {
					["op"] = "OpEq",
					["lhs"] = {
						["numberTargets"] = {},
					},
					["rhs"] = {
						["const"] = {
							["val"] = "1",
						},
					},
				},
			},
		},
		{
			["name"] = "multi_target",
			["value"] = {
				["not"] = {
					["val"] = {
						["variableRef"] = {
							["name"] = "single_target",
						},
					},
				},
			},
		},
		{
			["name"] = "use_cooldowns",
			["value"] = {
				["or"] = {
					["vals"] = {
						{
							["variableRef"] = {
								["name"] = "multi_target",
							},
						},
						{
							["dotIsActive"] = {
								["spellId"] = {
									["spellId"] = 10448,
								},
							},
						},
					},
				},
			},
		},
	},
}

-- ui/specs/shaman/enhancement/defaults.siml
ns.lists.enhancement = {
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
								["val"] = "75%",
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
						["spellId"] = 408510,
					},
				},
				["condition"] = {
					["not"] = {
						["val"] = {
							["auraIsActive"] = {
								["auraId"] = {
									["spellId"] = 408510,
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
						["spellId"] = 10614,
					},
				},
				["condition"] = {
					["cmp"] = {
						["op"] = "OpLe",
						["lhs"] = {
							["totemRemainingTime"] = {
								["totemType"] = "Air",
								["spells"] = {
									{
										["spellId"] = 10614,
										["seconds"] = 120,
									},
									{
										["spellId"] = 10627,
										["seconds"] = 120,
									},
								},
							},
						},
						["rhs"] = {
							["const"] = {
								["val"] = "2s",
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
						["spellId"] = 10442,
					},
				},
				["condition"] = {
					["cmp"] = {
						["op"] = "OpLe",
						["lhs"] = {
							["totemRemainingTime"] = {
								["totemType"] = "Earth",
								["spells"] = {
									{
										["spellId"] = 10442,
										["seconds"] = 120,
									},
									{
										["spellId"] = 10408,
										["seconds"] = 120,
									},
								},
							},
						},
						["rhs"] = {
							["const"] = {
								["val"] = "2s",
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
						["spellId"] = 10497,
					},
				},
				["condition"] = {
					["cmp"] = {
						["op"] = "OpLe",
						["lhs"] = {
							["totemRemainingTime"] = {
								["totemType"] = "Water",
								["spells"] = {
									{
										["spellId"] = 10497,
										["seconds"] = 60,
									},
									{
										["spellId"] = 1325256,
										["seconds"] = 12,
									},
									{
										["spellId"] = 10463,
										["seconds"] = 60,
									},
								},
							},
						},
						["rhs"] = {
							["const"] = {
								["val"] = "2s",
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
						["spellId"] = 10587,
					},
				},
				["condition"] = {
					["cmp"] = {
						["op"] = "OpLe",
						["lhs"] = {
							["totemRemainingTime"] = {
								["totemType"] = "Fire",
								["spells"] = {
									{
										["spellId"] = 10438,
										["seconds"] = 55,
									},
									{
										["spellId"] = 10587,
										["seconds"] = 20,
									},
									{
										["spellId"] = 16387,
										["seconds"] = 120,
									},
								},
							},
						},
						["rhs"] = {
							["const"] = {
								["val"] = "2s",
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
				["groupReference"] = {
					["groupName"] = "Single Target Rotation",
				},
				["condition"] = {
					["cmp"] = {
						["op"] = "OpEq",
						["lhs"] = {
							["numberTargets"] = {},
						},
						["rhs"] = {
							["const"] = {
								["val"] = "1",
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["groupReference"] = {
					["groupName"] = "AOE Rotation",
				},
				["condition"] = {
					["cmp"] = {
						["op"] = "OpGt",
						["lhs"] = {
							["numberTargets"] = {},
						},
						["rhs"] = {
							["const"] = {
								["val"] = "1",
							},
						},
					},
				},
			},
		},
	},
	["groups"] = {
		{
			["name"] = "Single Target Rotation",
			["actions"] = {
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 10448,
							},
						},
						["condition"] = {
							["not"] = {
								["val"] = {
									["dotIsActive"] = {
										["spellId"] = {
											["spellId"] = 10448,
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
								["spellId"] = 17364,
							},
						},
					},
				},
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 15208,
							},
						},
						["condition"] = {
							["and"] = {
								["vals"] = {
									{
										["auraIsKnown"] = {
											["auraId"] = {
												["spellId"] = 408498,
											},
										},
									},
									{
										["cmp"] = {
											["op"] = "OpEq",
											["lhs"] = {
												["auraNumStacks"] = {
													["auraId"] = {
														["spellId"] = 408498,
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
								},
							},
						},
					},
				},
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 10414,
							},
						},
					},
				},
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 408345,
							},
						},
					},
				},
			},
		},
		{
			["name"] = "AOE Rotation",
			["actions"] = {
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 10605,
							},
						},
						["condition"] = {
							["and"] = {
								["vals"] = {
									{
										["cmp"] = {
											["op"] = "OpGe",
											["lhs"] = {
												["talentRank"] = {
													["talentId"] = {
														["spellId"] = 16578,
													},
												},
											},
											["rhs"] = {
												["const"] = {
													["val"] = "3",
												},
											},
										},
									},
									{
										["auraIsActive"] = {
											["auraId"] = {
												["spellId"] = 17364,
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
												["autoTimeToNext"] = {
													["autoType"] = "MeleeAuto",
												},
											},
											["rhs"] = {
												["spellCastTime"] = {
													["spellId"] = {
														["spellId"] = 10605,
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
								["spellId"] = 408345,
							},
						},
					},
				},
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 10448,
							},
						},
						["condition"] = {
							["not"] = {
								["val"] = {
									["dotIsActive"] = {
										["spellId"] = {
											["spellId"] = 10448,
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
								["spellId"] = 17364,
							},
						},
					},
				},
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 10414,
							},
						},
					},
				},
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 15208,
							},
						},
						["condition"] = {
							["and"] = {
								["vals"] = {
									{
										["auraIsKnown"] = {
											["auraId"] = {
												["spellId"] = 408498,
											},
										},
									},
									{
										["cmp"] = {
											["op"] = "OpEq",
											["lhs"] = {
												["auraNumStacks"] = {
													["auraId"] = {
														["spellId"] = 408498,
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
			["name"] = "using_mcp",
			["value"] = {
				["spellIsKnown"] = {
					["spellId"] = {
						["itemId"] = 0,
					},
				},
			},
		},
	},
}
