-- POLPO ROBOT (stella N, summon): spara inchiostro come sempre. Ogni tanto pero' prova il MULTITASKING:
-- dalla testa escono quattro bracci meccanici in piu', ognuno con un attrezzo (chiave inglese, mestolo,
-- tazza, campanello), e fa giocoleria: "8 LAVORI INSIEME!". Ma i bracci si attorcigliano: "...OPS. NODO."
-- (sotto il nemico si accende il cerchio). "SBROGLIO!": i bracci girano come una trottola per sciogliersi
-- e gli attrezzi partono uno dopo l'altro sul nemico, "CLANG! TONK! DLIN! SPLASH!". "FATTO. ...QUASI.".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(150, 155, 170)
	local TOOLS = {
		{ "Block", Vector3.new(0.4, 1.6, 0.3), Color3.fromRGB(190, 190, 200), "CLANG!" },
		{ "Ball", Vector3.new(0.9, 0.9, 0.9), Color3.fromRGB(200, 140, 70), "TONK!" },
		{ "Cylinder", Vector3.new(0.8, 0.9, 0.9), Color3.fromRGB(240, 240, 240), "SPLASH!" },
		{ "Ball", Vector3.new(0.8, 0.8, 0.8), Color3.fromRGB(255, 210, 60), "DLIN!" },
	}

	local function bar(p, a, b)
		local len = (b - a).Magnitude
		if len > 0.05 then
			p.Size = Vector3.new(0.3, 0.3, len)
			p.CFrame = CFrame.lookAt((a + b) / 2, b)
		end
	end

	local function juggle(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[2] or STEEL
		local cV = item.colors[1] or Color3.fromRGB(140, 70, 200)
		local c = G.fxColor(item.fx, cV)
		S.hold(me, 3.4)
		local h = S.height(model)
		local L = 3.4
		local arms = {}
		for i = 1, 4 do
			local s = TOOLS[i]
			arms[i] = {
				a = S.part({ color = cA, mat = "Metal", life = L }),
				b = S.part({ color = cA, mat = "Metal", life = L }),
				tool = S.part({ shape = (s[1] ~= "Block") and s[1] or nil, size = s[2], color = s[3], mat = "Metal", life = L }),
				free = false,
			}
		end
		local st = { mode = 0, tw = 0, spin = 0, rate = 0 }
		S.loop(function(dt, tt)
			if not (arms[1].a.Parent and me.alive and model.Parent) then
				return false
			end
			st.spin = st.spin + dt * st.rate
			local root = me.pos + UP * (h * 0.7)
			for i = 1, 4 do
				local ar = arms[i]
				local ang = i * math.pi / 2 + st.spin
				local out = Vector3.new(math.cos(ang), 0, math.sin(ang))
				local reach = 2.6 * (1 - st.tw * 0.6)
				local elbow = root + out * reach * 0.6 + UP * 1.2
				local hand = root + out * reach + UP * (2.4 + math.sin(tt * 8 + i * 1.7) * (1 - st.tw) * 0.9)
				if st.tw > 0 then
					local tw = Vector3.new(math.cos(ang + st.tw * 3), 0, math.sin(ang + st.tw * 3))
					hand = hand:Lerp(root + UP * 3.4 + tw * 0.6, st.tw)
				end
				bar(ar.a, root, elbow)
				bar(ar.b, elbow, hand)
				if not ar.free then
					ar.tool.CFrame = CFrame.new(hand + UP * (0.5 + math.abs(math.sin(tt * 8 + i)) * 1.2 * (1 - st.tw))) * CFrame.Angles(tt * 4, i, 0)
				end
			end
			return true
		end, L)
		S.say(model, "8 LAVORI INSIEME!", cA, 0.7)
		local P
		G.after(0.8, function()
			if not (me.alive and S.alive(rec) and t.alive) then
				return
			end
			P = S.ground(G.pos(t))
			S.anim(0.4, function(a)
				st.tw = a
			end)
			S.say(model, "...OPS. NODO.", cA, 0.6)
			S.show("glyphs", model, { tx = "?!", c = cA, n = 4 })
			S.warn(P, 3.6, 1.4, c)
		end, "polpo nodo")
		G.after(1.5, function()
			if not (P and me.alive) then
				return
			end
			S.say(model, "SBROGLIO!", cA, 0.5)
			S.anim(0.4, function(a)
				st.rate = 25 * a
				st.tw = 1 - a
			end)
		end, "polpo sbroglio")
		for i = 1, 4 do
			G.after(1.8 + (i - 1) * 0.14, function()
				local ar = arms[i]
				if not (P and me.alive and S.alive(rec) and ar.tool.Parent) then
					return
				end
				ar.free = true
				local to = P + Vector3.new(math.cos(i * 1.6), 0, math.sin(i * 1.6)) * 1.2 + UP * 0.5
				S.fly(ar.tool, ar.tool.Position, to, 0.4, 3, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", P + UP * (4 + i * 0.6), { tx = TOOLS[i][4], c = TOOLS[i][3], size = 0.9 })
					S.fx("pop", { c = TOOLS[i][3], pos = to, r = 1.5 })
					S.hit(me, P, 3.6, 4 * k, { knock = 6, up = (i == 4) and 10 or 3, fx = item.fx, bag = rec })
					S.fade(ar.tool, 0.3)
				end, 2)
			end, "polpo lancio")
		end
		G.after(2.7, function()
			st.rate = 0
			if model.Parent then
				S.say(model, "FATTO. ...QUASI.", cA, 0.6)
			end
		end, "polpo fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 3.4,
				fn = function(me, t)
					return juggle(me, t, rec)
				end,
			}
		end,
	}
end
