-- SCIMMIA SPAZIALE (stella L, summon): la scimmietta col casco tira noccioline spaziali come sempre. Ogni
-- tanto fruga nello zaino e tira fuori una NOCCIOLINA GIGANTE, grande come lei: "MERENDA!". La lancia ad
-- arco sul nemico (il cerchio e' l'avviso): in volo il guscio si apre e "SNAP!", si richiude su di lui
-- che resta chiuso dentro come un seme. La scimmietta corre li', ci salta sopra (nuovo cerchio) e
-- "CRACK!": il guscio si spacca e il nemico schizza fuori in aria tutto frastornato. "GNAM... VUOTA?!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHELL = Color3.fromRGB(215, 175, 115)
	local DARK = Color3.fromRGB(160, 120, 70)

	local function nut(me, target, rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and me.alive and me.model) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 90))
		local P = S.ground(G.pos(target))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		S.hold(me, 2.7)
		S.say(me.model, "MERENDA!", c, 0.7)
		S.pose(me.model, "ArmL", CFrame.Angles(math.rad(-160), 0, 0), 0.25)
		S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-160), 0, 0), 0.25)
		local halves = {}
		for i = 1, 2 do
			local lobeA = S.part({ shape = "Ball", size = Vector3.new(2.2, 3.2, 3.2), color = SHELL, mat = "Sand", life = L })
			local lobeB = S.part({ shape = "Ball", size = Vector3.new(2, 2.8, 2.8), color = (i == 1) and SHELL or DARK, mat = "Sand", life = L })
			halves[i] = { a = lobeA, b = lobeB, sg = (i == 1) and 1 or -1 }
		end
		local st = { pos = me.pos + UP * 7, open = 0, crack = false }
		S.loop(function(dt, t)
			if st.crack or not halves[1].a.Parent then
				return false
			end
			for i = 1, 2 do
				local h = halves[i]
				local off = side * h.sg * (0.7 + 2.2 * st.open)
				local cf = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(0, 0, h.sg * st.open * 0.8)
				h.a.CFrame = cf + off - d * 1.1
				h.b.CFrame = cf + off + d * 1.2
			end
			return S.alive(rec)
		end, L)
		-- lancio ad arco
		G.after(0.3, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			P = S.ground(target.alive and G.pos(target) or P)
			S.warn(P, 3.3, 0.8, c)
			local from = st.pos
			S.anim(0.75, function(a)
				st.pos = from:Lerp(P + UP * 2, a) + UP * math.sin(a * math.pi) * 8
				st.open = math.sin(math.min(1, a * 1.3) * math.pi)
			end)
			if me.model then
				S.pose(me.model, "ArmL", CFrame.new(), 0.2)
				S.pose(me.model, "ArmR", CFrame.new(), 0.2)
			end
		end, "scimmia lancio")
		G.after(1.1, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			st.open = 0
			S.show("label", P + UP * 6, { tx = "SNAP!", c = c, size = 1.2 })
			S.fx("thud", { pos = P, r = 3 })
			S.hit(u, P, 3.3, 4 * k, { knock = 0, stun = 1.2, fx = item.fx, bag = rec })
		end, "scimmia snap")
		-- corre li' e ci salta sopra
		G.after(1.35, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.warn(P, 3.6, 0.75, c)
			S.say(me.model, "UH UH!", c, 0.5)
			local from = me.pos
			local to = S.ground(P - d * 3)
			S.anim(0.5, function(a)
				if me.alive then
					me.pos = from:Lerp(to, a)
				end
			end)
		end, "scimmia corsa")
		G.after(2.1, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			st.crack = true
			S.show("label", P + UP * 7, { tx = "CRACK!", c = c, size = 1.5 })
			S.show("props", P + UP * 2, { c = SHELL, n = 8, mode = "cube", dur = 0.7 })
			S.show("glyphs", P + UP * 4, { tx = "?", c = c, n = 4 })
			for i = 1, 2 do
				local h = halves[i]
				local p0 = h.a.Position
				S.fly(h.a, p0, S.ground(p0 + side * h.sg * 7) + UP, 0.5, 4, function()
					S.fade(h.a, 0.3)
				end, 2)
				S.fade(h.b, 0.3)
			end
			local _, list = S.hit(u, P, 3.6, 8 * k, { knock = 10, up = 38, fx = item.fx, bag = rec })
			for i = 1, #list do
				S.status(list[i].u, "confuse", 1.5)
			end
		end, "scimmia crack")
		G.after(2.5, function()
			if me.alive and me.model then
				S.say(me.model, "GNAM... VUOTA?!", c, 0.8)
			end
		end, "scimmia vuota")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6.5,
				range = 40,
				pause = 2.7,
				next = G.now() + 0.4,
				fn = function(me, t)
					return nut(me, t, rec)
				end,
			}
		end,
	}
end
