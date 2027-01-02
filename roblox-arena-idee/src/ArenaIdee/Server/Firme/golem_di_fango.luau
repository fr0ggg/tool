-- GOLEM DI FANGO (stella M, summon): il mostro di fango abbraccia e incolla i nemici come sempre. Ogni
-- tanto pero' si ferma e fa il PASTICCERE: "PAT! PAT! PAT!", impasta una TORTA DI FANGO a tre piani e in
-- cima spunta un lombrico come candelina: "CIAO!". Il golem la solleva sopra la testa, "UNA FETTA?",
-- (cerchio marrone = avviso) e gliela rovescia addosso: "SPLOTCH!". Chi la prende resta impiastricciato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MUD = Color3.fromRGB(110, 75, 45)
	local DARK = Color3.fromRGB(75, 50, 30)
	local WORM = Color3.fromRGB(235, 140, 150)
	local TIERS = { { 3.2, 0 }, { 2.4, 1.1 }, { 1.6, 2.2 } }

	local function cake(me, t, rec)
		if me.torta or not (me.alive and me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cM = item.colors[1] or MUD
		local cD = item.colors[2] or DARK
		local c = G.fxColor(item.fx, cM)
		me.torta = true
		S.hold(me, 2.8)
		local O = S.ground(G.pos(me))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		me.facing = d
		local L = 3.4
		local parts = {}
		for i = 1, 3 do
			parts[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.1, 0.1, 0.1), color = (i % 2 == 1) and cM or cD, mat = "Ground", life = L })
		end
		local worm = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.5, 0.5), color = WORM, life = L })
		worm.Transparency = 1
		local st = { cf = CFrame.new(O + d * 3.2 + UP * 0.55), grow = { 0, 0, 0 }, flip = 0 }
		S.loop(function()
			if not parts[1].Parent then
				return false
			end
			local cf = st.cf * CFrame.Angles(st.flip, 0, 0)
			for i = 1, 3 do
				local r = TIERS[i][1] * 2 * st.grow[i]
				parts[i].Size = Vector3.new(1.1, math.max(0.1, r), math.max(0.1, r))
				parts[i].CFrame = cf * CFrame.new(0, TIERS[i][2], 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
			worm.CFrame = cf * CFrame.new(0, 3.2, 0) * CFrame.Angles(0, 0, math.pi / 2 + math.sin(G.now() * 8) * 0.3)
			return true
		end, L)
		for i = 1, 3 do
			G.after((i - 1) * 0.25, function()
				if not (me.alive and me.model and me.model.Parent) then
					return
				end
				local arm = (i % 2 == 1) and "ArmL" or "ArmR"
				S.pose(me.model, arm, CFrame.Angles(-1.4, 0, 0), 0.1)
				G.after(0.12, function()
					if me.model and me.model.Parent then
						S.pose(me.model, arm, CFrame.new(), 0.1)
					end
				end, "golem di fango braccio")
				S.anim(0.2, function(a)
					st.grow[i] = S.ease.back(a)
				end)
				S.show("label", O + d * 3 + UP * (3 + i), { tx = "PAT!", c = cM, size = 0.8 })
			end, "golem di fango pat")
		end
		S.seq({
			{ 0.8, function()
				worm.Transparency = 0
				S.say(worm, "CIAO!", WORM, 0.5)
			end },
			{ 1.15, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.pose(me.model, "ArmL", CFrame.Angles(-2.8, 0, 0), 0.3)
				S.pose(me.model, "ArmR", CFrame.Angles(-2.8, 0, 0), 0.3)
				S.say(me.model, "UNA FETTA?", cM, 0.7)
				P = S.ground(G.pos(t))
				S.warn(P, 3.6, 0.85, c)
				local from = st.cf.Position
				local over = O + UP * (me.height or 6) + UP * 2
				S.anim(0.3, function(a)
					st.cf = CFrame.lookAt(from:Lerp(over, a), from:Lerp(over, a) + d)
				end)
			end },
			{ 1.5, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local from = st.cf.Position
				S.anim(0.5, function(a)
					local p = from:Lerp(P + UP * 3.4, a) + UP * (4 * a * (1 - a) * 5)
					st.cf = CFrame.lookAt(p, p + d)
					st.flip = math.pi * a
				end)
			end },
			{ 2.0, function()
				if me.model and me.model.Parent then
					S.pose(me.model, "ArmL", CFrame.new(), 0.3)
					S.pose(me.model, "ArmR", CFrame.new(), 0.3)
				end
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPLOTCH!", c = cM, size = 1.4 })
				S.show("props", P + UP, { c = cM, c2 = cD, n = 8, mode = "ball" })
				S.fx("poof", { c = cM, pos = P + UP, r = 3.5 })
				S.hit(me, P, 3.6, 9 * k, { knock = 10, slow = 2.5, stun = 0.5, fx = item.fx, bag = rec })
				S.part({ shape = "Cylinder", size = Vector3.new(0.2, 7, 7), cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2), color = cD, mat = "Ground", life = 1.4 })
				for i = 1, 3 do
					S.fade(parts[i], 0.5)
				end
				S.fly(worm, worm.Position, P + UP * 0.8, 0.3, 1)
				S.say(P + UP * 3, "AUGURI DI FANGO!", WORM, 0.8)
			end },
			{ 2.6, function()
				S.fade(worm, 0.4)
			end },
			{ 2.8, function()
				me.torta = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 30, pause = 2.8, next = G.now() + 0.5, fn = function(me, t)
				return cake(me, t, rec)
			end }
		end,
	}
end
