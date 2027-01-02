-- PELATA (stella K, beam): il raggio normale resta. Al primo colpo e poi ogni tre uno straccetto ti lucida la
-- testa con orgoglio, "SQUIIK! SQUIIK!", finche' brilla come una palla di vetro: "PLING!". Un raggio di sole
-- ci rimbalza sopra e a terra si accende la MACCHIOLINA DI LUCE del riflesso, che corre giocosa fino al
-- nemico e si ferma sotto di lui (avviso). "SPLENDO!": diventa una colonna di luce che lo abbaglia e lo spinge.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOTH = Color3.fromRGB(240, 80, 80)
	local SHINE = Color3.fromRGB(255, 250, 220)
	local GOLD = Color3.fromRGB(255, 215, 90)

	local function polish(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cL = item.colors[2] or SHINE
		local c = G.fxColor(item.fx, GOLD)
		local L = 3
		local st = { mode = "polish", spot = nil, lock = nil, r = 1.6 }
		local cloth = S.part({ size = Vector3.new(1.8, 0.15, 1.8), color = CLOTH, mat = "Fabric", life = 0.9 })
		local beam = S.part({ size = Vector3.new(0.4, 0.4, 1), color = cL, neon = true, transp = 1, life = L })
		local spot = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.2, 3.2), color = cL, neon = true, transp = 1, life = L })
		local function head()
			if u.root and u.root.Parent then
				return u.root.Position + UP * 3
			end
			return G.pos(u) + UP * 3
		end
		S.loop(function(dt, t)
			if not spot.Parent then
				return false
			end
			local h = head()
			if st.mode == "polish" then
				if cloth.Parent then
					local a = t * 14
					cloth.CFrame = CFrame.new(h + Vector3.new(math.cos(a), 0.6, math.sin(a)) * 1.1) * CFrame.Angles(math.sin(a) * 0.5, a, 0.3)
				end
			elseif st.spot and st.mode ~= "off" then
				if st.mode == "chase" and e.alive then
					local tgt = S.ground(G.pos(e))
					local dd = tgt - st.spot
					local step = math.min(dd.Magnitude, dt * 34)
					if dd.Magnitude > 0.05 then
						st.spot = st.spot + dd.Unit * step
					end
				end
				local sp = st.spot + UP * 0.2 + Vector3.new(0, math.abs(math.sin(t * 12)) * 0.3, 0)
				spot.Transparency = 0.15
				spot.Size = Vector3.new(0.3, 2 * st.r, 2 * st.r)
				spot.CFrame = CFrame.new(sp) * CFrame.Angles(0, 0, math.pi / 2)
				local len = (h - sp).Magnitude
				beam.Transparency = 0.35
				beam.CFrame = CFrame.lookAt((h + sp) / 2, sp)
				beam.Size = Vector3.new(0.4, 0.4, len)
			end
			return t < L - 0.05
		end, L)
		S.say(u.model, "SQUIIK! SQUIIK!", CLOTH, 0.6)
		S.show("sparkle", head(), { c = SHINE, n = 6 })
		S.seq({
			{ 0.65, function()
				if not (u.alive and e.alive) then
					st.mode = "off"
					return
				end
				S.fade(cloth, 0.15)
				local h = head()
				S.show("label", h + UP * 3, { tx = "PLING!", c = GOLD, size = 1.2 })
				S.fx("pop", { c = SHINE, pos = h, r = 2.5 })
				S.fx("line", { c = GOLD, from = h + UP * 40 + Vector3.new(8, 0, 0), to = h, w = 0.5 })
				local d = G.flatDir(G.pos(u), G.pos(e))
				st.spot = S.ground(G.pos(u) + d * 4)
				st.mode = "chase"
			end },
			{ 1.25, function()
				if st.mode ~= "chase" then
					return
				end
				st.mode = "lock"
				st.lock = st.spot
				st.r = 3.2
				S.warn(st.lock, 3.4, 0.65, c)
				S.say(st.lock + UP * 3, "TI HO VISTO!", GOLD, 0.6)
			end },
			{ 1.9, function()
				if st.mode ~= "lock" or not u.alive then
					return
				end
				local P = st.lock
				S.show("label", P + UP * 7, { tx = "SPLENDO!", c = GOLD, size = 1.3 })
				S.show("spot", P, { c = cL, r = 3.4 })
				S.show("flash", P, { c = SHINE, r = 9 })
				S.hit(u, P, 3.6, 7 * k, { knock = 20, up = 8, stun = 0.6, fx = item.fx, bag = w })
				st.mode = "off"
				S.fade(spot, 0.4)
				S.fade(beam, 0.2)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			G.after(0.1, function()
				polish(ps, item, w)
			end, "pelata")
		end,
	}
end
