-- PORTACHIAVI (stella L, melee): i due colpi tintinnanti fatti roteare per l'anellino restano. Al primo
-- colpo e poi ogni quattro: "DOVE HO MESSO LE CHIAVI?!". Il mazzo sparisce in uno sbuffo e ricompare per
-- terra sotto il nemico, col ciondolo trova-chiavi che lampeggia rosso, "BIP... BIP. BIP BIP" sempre piu'
-- veloce (il cerchio e' l'avviso). Al tuo fischio "FIIIU!" le chiavi gli esplodono intorno in una girandola
-- tintinnante, poi tornano volando da te passandogli attraverso: "TROVATE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(235, 190, 60)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local RED = Color3.fromRGB(255, 50, 50)
	local BEEPS = { { 0.25, "BIP..." }, { 0.55, "BIP." }, { 0.75, "BIP BIP" }, { 0.9, "BIPBIPBIP!" } }

	local function lost(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.keysBusy = G.now() + 3
		local k = S.mul(item)
		local cols = { item.colors[1] or GOLD, item.colors[2] or SILVER, Color3.fromRGB(90, 170, 240), Color3.fromRGB(120, 210, 110) }
		local c = G.fxColor(item.fx, RED)
		S.say(u.model, "DOVE HO MESSO LE CHIAVI?!", cols[1], 0.8)
		S.fx("poof", { c = cols[2], pos = G.pos(u) + UP * 2, r = 1.5 })
		G.after(0.2, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 45)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 12))
			local L = 2.3
			local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.6, 1.6), color = cols[1], mat = "Metal", life = L })
			local fob = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c, neon = true, life = L })
			local keys = {}
			for i = 1, 4 do
				keys[i] = S.part({ size = Vector3.new(0.35, 0.2, 1.8), color = cols[i], mat = "Metal", life = L })
			end
			local st = { pos = P + UP * 0.3, r = 1, spin = 0, blink = 3, lift = 0 }
			S.loop(function(dt, t)
				if not ring.Parent then
					return false
				end
				st.spin = st.spin + dt * (1 + st.lift * 14)
				local O = st.pos + UP * st.lift * 1.5
				ring.CFrame = CFrame.new(O) * CFrame.Angles(0, st.spin, math.pi / 2)
				for i = 1, 4 do
					local a = st.spin + i * math.pi / 2
					local dirv = Vector3.new(math.cos(a), 0, math.sin(a))
					local p = O + dirv * (st.r + 0.9)
					keys[i].CFrame = CFrame.lookAt(p, p + dirv) * CFrame.Angles(0, 0, t * 6 * st.lift)
				end
				fob.CFrame = CFrame.new(O + UP * 0.6)
				fob.Transparency = (math.sin(t * st.blink * 6) > 0) and 0 or 0.8
				return t < L
			end, L)
			S.warn(P, 3.5, 0.95, c)
			S.anim(0.95, function(a)
				st.blink = 3 + a * 9
			end)
			for i = 1, #BEEPS do
				G.after(BEEPS[i][1], function()
					S.say(fob, BEEPS[i][2], c, 0.25)
				end, "portachiavi")
			end
			local seen = {}
			S.seq({
				{ 0.95, function()
					if not (u.alive and u.root) then
						return
					end
					S.say(u.model, "FIIIU!", cols[2], 0.4)
					S.anim(0.25, function(a)
						st.lift = a
						st.r = 1 + 1.6 * a
					end)
					S.show("label", P + UP * 6, { tx = "TLIN TLIN!", c = cols[1], size = 1.1 })
					S.show("sparkle", P + UP * 1.5, { c = cols[1], n = 6 })
					S.hit(u, P, 3.5, 6 * k, { knock = 6, stun = 0.5, fx = item.fx, bag = w })
					S.warn(P, 3, 0.55, cols[1])
				end },
				{ 1.5, function()
					if not (u.alive and u.root) then
						return
					end
					local from = st.pos
					local last = from + UP * 1.5
					S.anim(0.35, function(a)
						if not (u.alive and u.root) then
							return
						end
						st.pos = from:Lerp(G.pos(u) - UP * 1.5, a) + UP * 3 * a * (1 - a)
						st.r = 2.6 - 2 * a
						local now = st.pos + UP * 1.5
						S.sweep(u, last, now, 2.2, 5 * k, { knock = 10, fx = item.fx, bag = w }, seen)
						last = now
					end, function()
						S.say(u.model, "TROVATE!", cols[1], 0.6)
						S.fade(ring, 0.2)
						S.fade(fob, 0.2)
						for i = 1, 4 do
							S.fade(keys[i], 0.2)
						end
					end)
				end },
			})
		end, "portachiavi")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.keysBusy or 0) then
				return
			end
			lost(ps, item, w)
		end,
	}
end
