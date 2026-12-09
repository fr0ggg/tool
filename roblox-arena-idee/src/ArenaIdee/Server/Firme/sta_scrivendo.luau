-- STA SCRIVENDO (stella O, shoot): i tre puntini a raffica restano. Al primo colpo e poi ogni quattro,
-- sopra il nemico compare il fumetto grigio con i tre puntini che saltellano: "STA SCRIVENDO...". Il
-- fumetto si allunga, si allunga, sempre di piu' (sembra un messaggio lunghissimo!) e sotto c'e' il
-- cerchio d'avviso. Alla fine il messaggio arriva: solo "OK."... ma pesa una tonnellata e gli cade in
-- testa: "TUNK!". Resta li' per terra un attimo, piccolo e offeso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(215, 218, 225)
	local DOT = Color3.fromRGB(110, 115, 125)
	local HEAVY = Color3.fromRGB(70, 75, 85)

	local function play(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		local k = S.mul(item)
		local cG = item.colors[1] or GREY
		local c = G.fxColor(item.fx, DOT)
		local L = 3
		local P = S.ground(G.pos(e))
		local face = G.flatDir(P, G.pos(u))
		if face.Magnitude < 0.1 then
			face = Vector3.new(0, 0, 1)
		end
		local B = P + UP * 8
		local bcf = CFrame.lookAt(B, B + face)
		local mid = S.part({ size = Vector3.new(1, 2.2, 0.6), color = cG, life = L })
		local capL = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2.2, 2.2), color = cG, life = L })
		local capR = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2.2, 2.2), color = cG, life = L })
		local tail = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cG, life = L })
		local dots = {}
		for i = 1, 3 do
			dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = DOT, life = L })
		end
		local st = { w = 0.4, g = 1, on = true }
		S.loop(function(dt, t)
			if not mid.Parent then
				return false
			end
			if not st.on then
				return true
			end
			local g = st.g
			local w = st.w
			mid.Size = Vector3.new(w * g + 0.05, 2.2 * g, 0.6)
			mid.CFrame = bcf
			capL.Size = Vector3.new(0.6, 2.2 * g, 2.2 * g)
			capR.Size = capL.Size
			capL.CFrame = bcf * CFrame.new(-w * g / 2, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
			capR.CFrame = bcf * CFrame.new(w * g / 2, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
			tail.CFrame = bcf * CFrame.new(-w * g / 2, -1.3 * g, 0)
			for i = 1, 3 do
				local hop = math.max(0, math.sin(t * 10 - i * 0.9)) * 0.4
				dots[i].CFrame = bcf * CFrame.new((i - 2) * (0.8 + w * 0.12) * g, hop * g, -0.35)
			end
			return true
		end, L)
		S.say(B + UP * 2, "STA SCRIVENDO...", DOT, 0.8)
		S.warn(P, 3.5, 1.7, c)
		S.anim(1.3, function(a)
			-- si allunga a scatti, come chi scrive e cancella
			st.w = 0.4 + 7 * (a + math.sin(a * 18) * 0.04)
		end)
		S.seq({
			{ 0.8, function()
				S.say(B + UP * 2.5, "ANCORA...", DOT, 0.5)
			end },
			{ 1.35, function()
				S.anim(0.15, function(a)
					st.g = 1 - a
				end, function()
					st.on = false
					S.remove(mid)
					S.remove(capL)
					S.remove(capR)
					S.remove(tail)
					for i = 1, 3 do
						S.remove(dots[i])
					end
				end)
			end },
			{ 1.45, function()
				local ok = S.part({ size = Vector3.new(2.6, 1.8, 1.6), color = HEAVY, mat = "Metal", life = 1.6 })
				ok.CFrame = CFrame.lookAt(B, B + face)
				S.say(ok, "OK.", Color3.new(1, 1, 1), 1.3)
				S.anim(0.35, function(a)
					local p = B:Lerp(P + UP * 0.9, a * a)
					ok.CFrame = CFrame.lookAt(p, p + face)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "TUNK!", c = HEAVY, size = 1.3 })
					S.fx("thud", { pos = P, r = 3.5 })
					S.shake(P, 0.6)
					S.hit(u, P, 3.5, 9 * k, { knock = 6, stun = 0.8, fx = item.fx, bag = w })
				end)
				G.after(1.2, function()
					if ok.Parent then
						S.fade(ok, 0.3)
					end
				end, "ok sparisce")
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.typT or -10) < 2.5 then
				return
			end
			w.typT = G.now()
			play(ps, item, w)
		end,
	}
end
