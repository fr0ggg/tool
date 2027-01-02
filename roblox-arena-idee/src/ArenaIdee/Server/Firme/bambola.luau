-- BAMBOLA (stella G, evocazione): la bambola di porcellana segue e morde come sempre, ma ogni tanto si
-- ferma, gira la testa all'indietro con un cigolio e sussurra "GIOCHIAMO?". Attorno al nemico spuntano sei
-- bamboline che si tengono per mano e fanno il girotondo stringendo il cerchio (avviso a terra), poi
-- "TUTTI GIU' PER TERRA!": cadono tutte verso il centro addosso a lui e si crepano con un "CRAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 6

	local function ring(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local pink = item.colors[1] or Color3.fromRGB(240, 160, 190)
		local cream = item.colors[2] or Color3.fromRGB(250, 235, 215)
		local fxc = G.fxColor(item.fx, Color3.fromRGB(120, 60, 160))
		S.hold(me, 2.4)
		local P = S.ground(G.pos(t))
		me.facing = G.flatDir(me.pos, P)
		S.pose(model, "Head", CFrame.Angles(0, math.rad(170), 0), 0.5)
		S.say(model, "CRIIIK... GIOCHIAMO?", cream, 1)
		-- le bamboline: vestito e testa
		local dolls = {}
		for i = 1, N do
			dolls[i] = {
				body = S.part({ shape = "Wedge", size = Vector3.new(1, 1.4, 1), color = (i % 2 == 0) and pink or fxc, life = 2.6 }),
				head = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cream, mat = "Glass", life = 2.6 }),
			}
		end
		local st = { r = 7, fall = 0, ang = 0 }
		S.show("bubble", P + UP * 6, { tx = "GIRO GIRO TONDO...", c = cream })
		S.loop(function(dt, tt)
			if not dolls[1].body.Parent then
				return false
			end
			if st.fall == 0 then
				st.ang = st.ang + dt * 2.6
			end
			for i = 1, N do
				local a = st.ang + (i / N) * math.pi * 2
				local off = Vector3.new(math.cos(a), 0, math.sin(a))
				local hop = (st.fall == 0) and math.abs(math.sin(tt * 8 + i)) * 0.5 or 0
				local base = S.ground(P + off * st.r) + UP * hop
				-- cade di faccia verso il centro
				local cf = CFrame.lookAt(base, base - off) * CFrame.Angles(-st.fall * math.pi / 2, 0, 0)
				dolls[i].body.CFrame = cf * CFrame.new(0, 0.7, 0)
				dolls[i].head.CFrame = cf * CFrame.new(0, 1.85, 0)
			end
			return tt < 2.6
		end, 2.7)
		S.anim(1.4, function(a)
			st.r = 7 - 3.6 * a
		end)
		G.after(0.4, function()
			if me.alive and S.alive(rec) then
				S.warn(P, 4, 1, fxc)
			end
		end, "bambola avviso")
		G.after(1.4, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.show("label", P + UP * 6, { tx = "TUTTI GIU' PER TERRA!", c = pink, size = 1.2 })
			S.anim(0.2, function(a)
				st.fall = a
			end, function()
				S.show("label", P + UP * 3, { tx = "CRAC!", c = cream, size = 1 })
				S.show("props", P + UP, { mode = "wedge", c = cream, c2 = pink, n = 12, size = 0.4 })
				S.fx("pulse", { c = fxc, pos = P, r = 4 })
				S.hit(me, P, 4, 9 * k, { knock = 15, stun = 0.6, fx = item.fx, bag = rec })
				for i = 1, N do
					S.fade(dolls[i].body, 0.6)
					S.fade(dolls[i].head, 0.6)
				end
			end)
		end, "bambola girotondo")
		G.after(2, function()
			if me.alive and model.Parent then
				S.pose(model, "Head", CFrame.new(), 0.4)
				S.say(model, "ANCORA?", pink, 0.8)
			end
		end, "bambola")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 26, pause = 2, next = G.now() + 0.3, fn = function(me, t)
				return ring(me, t, rec)
			end }
		end,
	}
end
