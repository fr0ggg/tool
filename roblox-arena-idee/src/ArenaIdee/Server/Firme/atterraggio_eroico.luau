-- ATTERRAGGIO DA SUPEREROE (stella Q, move): il salto altissimo resta. "ARRIVOOO!": quando atterri su un
-- ginocchio col pugno a terra, il pavimento attorno a te diventa morbido come un budino e si alza un'ONDA
-- DI PIASTRELLE ad anello che corre verso l'esterno (il grande cerchio e' l'avviso): chi e' sulla sua strada
-- viene sbalzato in aria. Intanto tu, ancora in ginocchio: "AHI... IL GINOCCHIO!". Poi ti rialzi: "PERO'
-- CHE STILE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(40, 90, 220)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local STONE = Color3.fromRGB(150, 145, 140)
	local N = 16
	local RMAX = 19

	local function land(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BLUE
		local cS = item.colors[2] or SILVER
		local c = G.fxColor(item.fx, cS)
		S.say(u.model, "ARRIVOOO!", cB, 0.8)
		G.after(1.15, function()
			if not u.alive then
				return
			end
			local C = S.ground(G.pos(u))
			S.fx("crater", { pos = C, r = 4 })
			S.shake(C, 1)
			S.show("label", C + UP * 6, { tx = "TUNF!", c = cB, size = 1.2 })
			S.warn(C, RMAX, 0.65, c)
			local tiles = {}
			for i = 1, N do
				tiles[i] = S.part({ size = Vector3.new(2.4, 1, 1.6), color = (i % 2 == 0) and STONE or cS, mat = "Slate", transp = 1, life = 2.6 })
			end
			local seen = {}
			local st = { r = 2, on = false, h = 0 }
			S.loop(function(dt, t)
				if not tiles[1].Parent then
					return false
				end
				for i = 1, N do
					local a = i * math.pi * 2 / N
					local off = Vector3.new(math.cos(a), 0, math.sin(a))
					local p = C + off * st.r + UP * (st.h * (0.8 + 0.4 * math.sin(t * 20 + i)))
					tiles[i].CFrame = CFrame.lookAt(p, p + off) * CFrame.Angles(-0.5 * st.h / 3, 0, 0)
				end
				if st.on and u.alive then
					local list = S.targets(u.team, C, st.r + 2)
					for j = 1, #list do
						local o = list[j].u
						local op = G.pos(o)
						local flat = Vector3.new(op.X - C.X, 0, op.Z - C.Z).Magnitude
						if not seen[o] and math.abs(flat - st.r) < 2.2 then
							seen[o] = true
							S.hitOne(u, o, 11 * k, { knock = 35, up = 26, fx = item.fx, bag = bag })
							S.show("label", op + UP * 5, { tx = "HOP!", c = c, size = 0.9 })
						end
					end
				end
				return true
			end, 2.6)
			S.seq({
				{ 0.3, function()
					if u.alive then
						S.say(u.model, "AHI... IL GINOCCHIO!", cS, 1)
					end
				end },
				{ 0.65, function()
					if not u.alive then
						return
					end
					st.on = true
					for i = 1, N do
						tiles[i].Transparency = 0
					end
					S.anim(0.2, function(a)
						st.h = 3 * a
					end)
					S.anim(1.3, function(a)
						st.r = 2 + (RMAX - 2) * a
					end, function()
						st.on = false
						S.anim(0.3, function(a)
							st.h = 3 * (1 - a)
						end)
						for i = 1, N do
							S.fade(tiles[i], 0.35)
						end
					end)
				end },
				{ 2.1, function()
					if u.alive then
						S.say(u.model, "PERO' CHE STILE!", cB, 0.9)
						S.show("sparkle", G.pos(u) + UP * 3, { c = cS, n = 8 })
					end
				end },
			})
		end, "atterraggio eroico")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			land(ps, item)
		end,
	}
end
