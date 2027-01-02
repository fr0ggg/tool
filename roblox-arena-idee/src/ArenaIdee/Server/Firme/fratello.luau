-- FRATELLO (stella E, evocazione): tuo fratello maggiore arriva, ti scompiglia i capelli ("EHI, NANO!"),
-- poi punta il nemico: un cerchio gli si accende sotto i piedi e lui gli soffia la merenda di mano
-- ("MERENDA MIA!"). Il nemico, offeso, per un po' si dimentica di attaccare e gli corre dietro mentre lui
-- scappa col panino in mano ("NON MI PRENDI!"). Alla fine se lo mangia e gli tira la crosta in testa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BREAD = Color3.fromRGB(225, 180, 110)
	local SALAD = Color3.fromRGB(110, 200, 70)
	local TEASE = Color3.fromRGB(255, 230, 90)

	local function prank(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, TEASE)
		S.hold(me, 3.8)
		local o = S.owner(rec)
		if o and o.alive and (G.pos(o) - me.pos).Magnitude < 16 then
			me.facing = G.flatDir(me.pos, G.pos(o))
			S.pose(model, "ArmR", CFrame.Angles(math.rad(-150), 0, 0), 0.15)
			S.say(model, "EHI, NANO!", c, 0.7)
			S.show("glyphs", o, { tx = "~", c = c, n = 4, mode = "burst", dur = 0.4 })
		else
			S.say(model, "GUARDA QUA...", c, 0.7)
		end
		local victim, tp
		local snack = {}
		S.seq({
			{ 0.4, function()
				S.pose(model, "ArmR", CFrame.new(), 0.15)
				if not (me.alive and t.alive and S.alive(rec)) then
					return
				end
				-- punta il nemico: il cerchio resta fermo dove si trova adesso
				victim = t
				tp = S.ground(G.pos(t))
				S.warn(tp, 3.5, 0.6, c)
				local from = me.pos
				local stand = tp - G.flatDir(from, tp) * 2.5
				S.anim(0.55, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(stand, S.ease.inOut(a)))
						me.facing = G.flatDir(me.pos, tp)
					end
				end)
			end },
			{ 1.0, function()
				if not (me.alive and S.alive(rec) and tp) then
					return
				end
				S.pose(model, "ArmR", CFrame.Angles(math.rad(-90), 0, 0), 0.1)
				S.say(model, "MERENDA MIA!", c, 0.8)
				local n, list = S.hit(me, tp, 3.5, 5 * k, { knock = 12, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					local v = list[i].u
					S.status(v, "charm", 3, 1, me)
					S.say(G.pos(v) + UP * 3, "EHI! LA MIA MERENDA!", Color3.fromRGB(255, 120, 100), 1)
				end
				-- il panino passa di mano
				snack[1] = S.part({ size = Vector3.new(1.1, 0.3, 0.8), color = BREAD, life = 3.2 })
				snack[2] = S.part({ size = Vector3.new(1.2, 0.15, 0.9), color = SALAD, life = 3.2 })
				snack[3] = S.part({ size = Vector3.new(1.1, 0.3, 0.8), color = BREAD, life = 3.2 })
				local from = tp + UP * 2.5
				S.anim(2.2, function(a)
					if not (me.alive and model.Parent) then
						return
					end
					local hand = (S.cf(model) * CFrame.new(0.9, 1, -0.9)).Position
					local p = a < 0.12 and from:Lerp(hand, a / 0.12) or hand
					for i = 1, 3 do
						if snack[i].Parent then
							snack[i].CFrame = CFrame.new(p + UP * ((i - 2) * 0.22)) * CFrame.Angles(0, a * 6, 0)
						end
					end
				end)
				-- scappa via ridendo
				local away = G.flatDir(tp, me.pos)
				if away.Magnitude < 0.5 then
					away = -me.facing
				end
				local start = me.pos
				S.anim(1.6, function(a)
					if me.alive then
						me.pos = S.ground(start + away * 16 * a + Vector3.new(-away.Z, 0, away.X) * math.sin(a * 9) * 1.5)
						me.facing = away
					end
				end)
				S.seq({ { 0.4, function()
					if me.alive and model.Parent then
						S.say(model, "NON MI PRENDI!", c, 1)
						S.pose(model, "ArmR", CFrame.Angles(math.rad(-160), 0, 0), 0.15)
					end
				end } })
			end },
			{ 2.7, function()
				if not (me.alive and model.Parent and S.alive(rec)) then
					return
				end
				S.say(model, "GNAM!", c, 0.6)
				for i = 1, 3 do
					S.remove(snack[i])
				end
				if victim and victim.alive then
					local vp = S.ground(G.pos(victim))
					me.facing = G.flatDir(me.pos, vp)
					S.warn(vp, 3, 0.6, c)
					local crust = S.part({ size = Vector3.new(0.9, 0.25, 0.4), color = BREAD, life = 1 })
					S.fly(crust, me.pos + UP * 3, vp + UP * 2, 0.6, 4, function()
						S.remove(crust)
						if me.alive and S.alive(rec) then
							S.show("label", vp + UP * 4, { tx = "TOC!", c = c })
							S.hit(me, vp, 3, 3 * k, { knock = 15, fx = item.fx, bag = rec })
						end
					end, 3)
				end
			end },
			{ 3.4, function()
				if model.Parent then
					S.pose(model, "ArmR", CFrame.new(), 0.2)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 3.6,
				next = G.now() + 0.3,
				fn = function(me, t)
					return prank(me, t, rec)
				end,
			}
		end,
	}
end
