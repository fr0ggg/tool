-- PANDA (stella C): il panda si raggomitola in una grossa palla bianca e nera ("ROTOLONE!") e sulla
-- strada verso il nemico si accendono tre cerchi: la palla rimbalza tre volte, "TUMP!" a ogni cerchio,
-- e chi ci sta sotto viene schiacciato e sbalzato. All'ultimo rimbalzo la palla si apre in uno sbuffo:
-- il panda si siede sul sedere, tira fuori una canna di bambu' e la sgranocchia ("CRUNCH!") a morsi,
-- e la canna si accorcia: ogni morso lo cura. Poi si rialza e torna a fare da scudo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 240)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local BAMBOO = Color3.fromRGB(120, 190, 70)
	local NODE = Color3.fromRGB(80, 140, 45)

	local function munch(me, rec)
		local model = me.model
		if not (me.alive and model and model.Parent) then
			return
		end
		-- seduto: zampe di dietro avanti, zampa davanti alzata con il bambu'
		S.pose(model, "LegBL", CFrame.Angles(math.rad(-75), 0, 0), 0.25)
		S.pose(model, "LegBR", CFrame.Angles(math.rad(-75), 0, 0), 0.25)
		S.pose(model, "LegFR", CFrame.Angles(math.rad(-85), 0, 0), 0.25)
		local h = math.clamp(me.height or 3, 2, 10)
		local stick = S.part({ size = Vector3.new(0.35, h * 0.9, 0.35), shape = "Cylinder", color = BAMBOO, life = 2.4 })
		local node = S.part({ size = Vector3.new(0.12, 0.42, 0.42), shape = "Cylinder", color = NODE, life = 2.4 })
		local leaf = S.part({ size = Vector3.new(0.1, 0.5, 1.1), shape = "Wedge", color = NODE, life = 2.4 })
		S.say(model, "GNAM!", BAMBOO, 0.7)
		local bites = 0
		S.anim(2, function(a)
			if not (me.alive and stick.Parent) then
				return
			end
			-- la canna si accorcia morso dopo morso
			local len = h * 0.9 * (1 - 0.75 * math.floor(a * 3) / 3)
			local side = Vector3.new(-me.facing.Z, 0, me.facing.X)
			local hand = G.pos(me) + me.facing * (h * 0.35) + side * (h * 0.15) + UP * (h * 0.15)
			local tilt = CFrame.lookAt(hand, hand + me.facing) * CFrame.Angles(math.rad(-60 + math.sin(a * 30) * 6), 0, 0)
			stick.Size = Vector3.new(len, 0.35, 0.35)
			stick.CFrame = tilt * CFrame.new(0, len / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
			node.CFrame = tilt * CFrame.new(0, len * 0.4, 0) * CFrame.Angles(0, 0, math.pi / 2)
			leaf.CFrame = tilt * CFrame.new(0, len, 0.3)
			local b = math.floor(a * 3 + 0.2)
			if b > bites and bites < 3 then
				bites = b
				S.show("label", G.pos(me) + UP * (h + 1), { tx = "CRUNCH!", c = BAMBOO })
				S.show("props", hand + UP * len, { c = BAMBOO, n = 4, mode = "wedge" })
				local hp, max = G.getHp(me)
				if hp < max then
					G.heal(me, math.min(max * 0.06, 25) * math.clamp(S.mul(rec.item), 0.8, 1.5), me)
				end
			end
		end, function()
			S.remove(stick)
			S.remove(node)
			S.remove(leaf)
			if model.Parent then
				for _, leg in ipairs({ "LegBL", "LegBR", "LegFR" }) do
					S.pose(model, leg, CFrame.new(), 0.3)
				end
			end
			if me.alive then
				S.say(model, "PRONTO!", WHITE, 0.6)
			end
		end)
	end

	local function rollOut(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, BLACK)
		S.hold(me, 4.6)
		local from = me.pos
		local dir = G.flatDir(from, G.pos(t))
		me.facing = dir
		local d = math.clamp((G.pos(t) - from).Magnitude, 3, 22)
		local marks = { d * 0.6, d + 2, d + 6 }
		local D = math.clamp(math.max(me.height or 3, (me.radius or 1.5) * 2) * 1.35, 3, 12)
		local pts = {}
		for i = 1, 3 do
			pts[i] = S.ground(from + dir * marks[i])
			S.warn(pts[i], D * 0.75, 0.8 + 0.35 * i, c)
		end
		S.say(model, "ROTOLONE!", WHITE, 0.8)
		-- la palla: bianca con la fascia nera e le orecchie nere che girano
		local ball = S.part({ size = Vector3.new(D, D, D), shape = "Ball", color = WHITE, life = 2.4 })
		local belt = S.part({ size = Vector3.new(D * 0.3, D * 1.02, D * 1.02), shape = "Cylinder", color = BLACK, life = 2.4 })
		local ears = {}
		for i = 1, 2 do
			ears[i] = S.part({ size = Vector3.new(D * 0.3, D * 0.3, D * 0.3), shape = "Ball", color = BLACK, life = 2.4 })
		end
		S.fx("poof", { pos = from, r = D * 0.6, c = WHITE })
		local function place(p, roll)
			local cf = S.face(p, dir) * CFrame.Angles(-roll, 0, 0)
			ball.CFrame = cf
			belt.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
			for i = 1, 2 do
				ears[i].CFrame = cf * CFrame.new((i == 1 and -1 or 1) * D * 0.25, D * 0.42, 0)
			end
		end
		place(from + UP * (D / 2), 0)
		-- ondeggia un po' prima di partire (si prende la rincorsa)
		S.anim(0.8, function(a)
			if ball.Parent and me.alive then
				place(from + UP * (D / 2) - dir * (math.sin(a * math.pi) * 1.2), -math.sin(a * math.pi) * 1.2)
			end
		end)
		local prev = from
		for i = 1, 3 do
			S.seq({
				{ 0.8 + 0.35 * (i - 1), function()
					if not (me.alive and ball.Parent and S.alive(rec)) then
						return
					end
					local a0 = prev
					local b0 = pts[i]
					prev = b0
					S.anim(0.35, function(a)
						if not (me.alive and ball.Parent) then
							return
						end
						local p = a0:Lerp(b0, a)
						me.pos = p
						place(p + UP * (D / 2 + 4 * a * (1 - a) * 3), ((i - 1) + a) * 3)
					end, function()
						if not (me.alive and S.alive(rec)) then
							return
						end
						S.fx("thud", { pos = b0, r = D * 0.6 })
						S.show("label", b0 + UP * (D + 1), { tx = "TUMP!", c = WHITE })
						S.hit(me, b0, D * 0.75, 5 * k, { knock = (i == 3) and 45 or 10, up = (i == 3) and 40 or 8, fx = item.fx, bag = rec })
					end)
				end },
			})
		end
		-- la palla si apre e il panda si siede a mangiare
		S.seq({
			{ 0.8 + 1.05 + 0.15, function()
				if ball.Parent then
					S.fx("poof", { pos = ball.Position, r = D * 0.8, c = WHITE })
					S.show("props", ball.Position, { c = BLACK, n = 5, mode = "ball" })
				end
				S.remove(ball)
				S.remove(belt)
				S.remove(ears[1])
				S.remove(ears[2])
				if me.alive and S.alive(rec) then
					munch(me, rec)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 24,
				pause = 4.4,
				next = G.now() + 1,
				fn = function(me, t)
					return rollOut(me, t, rec)
				end,
			}
		end,
	}
end
