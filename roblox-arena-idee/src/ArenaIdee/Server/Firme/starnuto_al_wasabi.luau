-- STARNUTO AL WASABI (stella P, force): le folate che respingono restano. Al primo uso e poi ogni tre un
-- ciuffetto di wasabi con gli occhietti ti fa dire "PICCANTE!" e ti fai vento alla bocca con le due mani,
-- sempre piu' forte, finche' girano sopra la testa come pale: "FFF-FFF... DECOLLO!". Fai un balzo in volo
-- su una nuvoletta verde e atterri con uno sbuffo, "PUFF!", che corre avanti lungo la striscia accesa
-- (l'avviso) e travolge il nemico. Il ciuffetto, soddisfatto: "...ORA VA MEGLIO".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(150, 220, 90)
	local DARK = Color3.fromRGB(30, 40, 30)
	local SKIN = Color3.fromRGB(245, 205, 170)

	local function fan(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.wasT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREEN
		local c = G.fxColor(item.fx, cG)
		local L = 3
		local blob = S.part({ shape = "Ball", size = Vector3.new(1, 0.85, 1), color = cG, life = L })
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.22, 0.22, 0.22), color = DARK, life = L })
		end
		local hands = {}
		for i = 1, 2 do
			hands[i] = S.part({ size = Vector3.new(0.3, 0.9, 1.3), color = SKIN, life = L })
		end
		-- spd = velocita' delle mani, up = 0 davanti alla bocca .. 1 sopra la testa
		local st = { spd = 4, up = 0, ang = 0 }
		S.loop(function(dt, t)
			if not (hands[1].Parent and u.alive) then
				return false
			end
			local d = u.root.CFrame.LookVector
			d = Vector3.new(d.X, 0, d.Z)
			d = d.Magnitude > 0.1 and d.Unit or Vector3.new(0, 0, -1)
			local mouth = G.pos(u) + UP * 1.6 + d * 1.2
			local top = G.pos(u) + UP * 4.2
			st.ang = st.ang + dt * st.spd
			local C = mouth:Lerp(top, st.up)
			for i = 1, 2 do
				local a = st.ang + i * math.pi
				local off
				if st.up < 0.5 then
					off = UP * math.sin(a) * 0.7 + d * 0.3
				else
					off = Vector3.new(math.cos(a), 0, math.sin(a)) * 1.3
				end
				hands[i].CFrame = CFrame.lookAt(C + off, C + off * 2 + UP * 0.01)
			end
			if blob.Parent then
				local bp = G.pos(u) + UP * 2.6 + d * 1.6 + UP * math.abs(math.sin(t * 8)) * 0.3
				blob.CFrame = CFrame.lookAt(bp, bp - d)
				local side = Vector3.new(-d.Z, 0, d.X)
				eyes[1].Position = bp - d * 0.45 + side * 0.2 + UP * 0.15
				eyes[2].Position = bp - d * 0.45 - side * 0.2 + UP * 0.15
			end
			return true
		end, L)
		S.say(blob, "PICCANTE!", c, 0.6)
		S.show("label", G.pos(u) + UP * 5, { tx = "HOT!", c = Color3.fromRGB(255, 90, 70), size = 0.9 })
		S.anim(0.8, function(a)
			st.spd = 4 + 40 * a
			st.up = math.clamp((a - 0.5) * 2, 0, 1)
		end)
		S.seq({
			{ 0.35, function()
				S.say(u.model, "FFF-FFF-FFF...", cG, 0.5)
			end },
			{ 0.85, function()
				if not (u.alive and e.alive and w.item == item) then
					return
				end
				local P = S.ground(G.pos(e))
				local A = S.ground(G.pos(u))
				local d = G.flatDir(A, P)
				if d.Magnitude < 0.1 then
					d = S.dir(u, ps.aim)
				end
				-- atterri a meta' strada e lo sbuffo verde corre avanti lungo la striscia
				local Lp = A + d * math.min(6, (P - A).Magnitude * 0.5)
				st.P = Lp
				st.d = d
				S.say(u.model, "DECOLLO!", cG, 0.5)
				S.part({ size = Vector3.new(3, 0.1, 18), color = c, neon = true, transp = 0.6, life = 1.4, shadow = false,
					cf = CFrame.lookAt(Lp + d * 9 + UP * 0.06, Lp + d * 18 + UP * 0.06) })
				S.warn(P, 3, 1.1, c)
				local cloud = S.part({ shape = "Ball", size = Vector3.new(3, 1.2, 3), color = cG, transp = 0.2, mat = "Fabric", life = 1.4, pos = A + UP * 0.2 })
				S.ride(u, cloud, 1.1)
				S.anim(0.95, function(a)
					if cloud.Parent then
						cloud.Position = A:Lerp(Lp, S.ease.inOut(a)) + UP * (0.2 + 4 * math.sin(a * math.pi))
					end
				end, function()
					S.fade(cloud, 0.2)
				end)
			end },
			{ 1.9, function()
				S.unride(u)
				if not (st.P and u.alive and w.item == item) then
					return
				end
				local Lp, d = st.P, st.d
				S.show("label", Lp + UP * 5, { tx = "PUFF!", c = cG, size = 1.3 })
				S.show("ring", Lp + UP * 0.5, { c = c, n = 2, r = 4 })
				S.fx("pulse", { c = c, pos = Lp, r = 3 })
				local seen = {}
				local last = Lp
				S.anim(0.35, function(a)
					local now = Lp + d * (18 * a)
					S.sweep(u, last + UP, now + UP, 3, 9 * k, { knock = 24, up = 8, stun = 0.4, fx = item.fx, bag = bag }, seen)
					if math.floor(a * 6) ~= math.floor((a - 0.08) * 6) then
						S.show("smoke", now + UP, { c = cG, n = 2 })
					end
					last = now
				end)
				st.spd = 6
				st.up = 0
			end },
			{ 2.3, function()
				S.say(blob, "...ORA VA MEGLIO", cG, 0.6)
			end },
			{ 2.7, function()
				S.fade(blob, 0.3)
				for i = 1, 2 do
					S.fade(eyes[i], 0.3)
					S.fade(hands[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.wasT or 0) then
				return
			end
			fan(ps, item, w)
		end,
	}
end
