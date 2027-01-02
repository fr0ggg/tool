-- PAPPAGALLO (stella D, creatura): il pappagallo becca e confonde come sempre. Ogni tanto vola a un
-- palmo dal naso del nemico, gonfia le piume e lo prende in giro con la voce stridula: "SEI LENTO!
-- SEI LENTO!", sbattendo le ali. Il nemico si arrabbia (fumo rosso, "GRRR!") e parte alla cieca;
-- intanto a terra davanti a lui si stende una piuma enorme (l'avviso): ci inciampa e cade lungo
-- disteso, "PATAPUM!", fra le stelline. Il pappagallo ride: "AH AH AH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 70, 50)
	local GOLD = Color3.fromRGB(255, 220, 60)
	local LINES = { "SEI LENTO!", "SEI LENTO!", "LENTOOO!" }

	local function tease(me, t, rec)
		if not (me.model and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[3] or Color3.fromRGB(60, 120, 255))
		S.hold(me, 2.2)
		local from = me.pos
		local flaps = 0
		-- vola davanti al naso del nemico e sbatte le ali
		S.anim(1.2, function(a)
			if not (me.alive and t.alive and me.model.Parent) then
				return
			end
			local tp = G.pos(t)
			local face = G.flatDir(tp, me.pos)
			me.pos = from:Lerp(tp + face * 3.5 + UP * 2.5, math.min(1, a * 3))
			me.facing = -face
			-- un battito d'ali ogni 0,1 s
			if a * 12 >= flaps then
				flaps = flaps + 1
				local flap = (flaps % 2 == 0) and 0.9 or -0.5
				S.pose(me.model, "WingL", CFrame.Angles(0, 0, -flap), 0.09)
				S.pose(me.model, "WingR", CFrame.Angles(0, 0, flap), 0.09)
			end
		end)
		for i = 1, #LINES do
			S.seq({
				{ (i - 1) * 0.4, function()
					if me.model and me.model.Parent then
						S.say(me.model, LINES[i], GOLD, 0.45)
					end
				end },
			})
		end
		S.seq({
			-- il nemico si arrabbia: la piuma enorme davanti ai suoi piedi e' l'avviso
			{ 0.6, function()
				if not (t.alive and me.alive) then
					return
				end
				local tp = S.ground(G.pos(t))
				local run = G.flatDir(tp, me.pos)
				local spot = S.ground(tp + run * 2)
				S.show("smoke", t, { c = RED, n = 5 })
				S.show("label", tp + UP * 5, { tx = "GRRR!", c = RED })
				S.status(t, "confuse", 1.5, 1, me)
				S.warn(spot, 4, 0.8, c)
				local feather = S.part({ size = Vector3.new(1.2, 0.15, 5), cf = S.face(spot + UP * 0.1, run) * CFrame.Angles(0, 0.5, 0), color = c, neon = true, transp = 0.2, life = 2 })
				S.seq({
					{ 0.8, function()
						S.pose(me.model, "WingL", CFrame.new(), 0.1)
						S.pose(me.model, "WingR", CFrame.new(), 0.1)
						if not (me.alive and S.alive(rec)) then
							return
						end
						S.show("label", spot + UP * 4, { tx = "PATAPUM!", c = GOLD })
						S.show("glyphs", spot, { tx = "*", c = GOLD, n = 6, mode = "orbit", r = 2 })
						S.fx("thud", { pos = spot, r = 4 })
						S.hit(me, spot, 4, 8 * k, { knock = 25, stun = 0.8, fx = item.fx, bag = rec })
						if me.model and me.model.Parent then
							S.say(me.model, "AH AH AH!", GOLD, 0.8)
						end
						S.fade(feather, 0.6)
					end },
				})
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 28,
				pause = 2.2,
				fn = function(me, t)
					return tease(me, t, rec)
				end,
			}
		end,
	}
end
