-- INDEBOLIRE (stella T, beam): il raggio che rimpicciolisce e rallenta resta. Al primo colpo e poi ogni tre,
-- sopra il nemico compare la sua BARRA DELLA FORZA, con tre tacche lilla tutte piene: "FORZA AL MASSIMO!".
-- Ma il raggio la svuota: una tacca alla volta si stacca, diventa un blocco pesante e gli cade addosso
-- ("TUNK!", ogni blocco ha il suo cerchio d'avviso). Quando l'ultima tacca e' caduta la barra lampeggia
-- vuota, "VUOTA!", e lui resta lento e debole.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(165, 165, 175)
	local LILAC = Color3.fromRGB(190, 150, 230)
	local FRAME = Color3.fromRGB(40, 40, 50)

	local function drain(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cA = item.colors[2] or LILAC
		local cB = item.colors[1] or GREY
		local c = G.fxColor(item.fx, cA)
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 2.9
		local back = S.part({ size = Vector3.new(6.4, 1.6, 0.4), color = FRAME, life = L })
		local notches = {}
		for i = 1, 3 do
			notches[i] = { p = S.part({ size = Vector3.new(1.8, 1.1, 0.6), color = cA, neon = true, life = L }), free = false }
		end
		-- la barra segue il nemico finche' le tacche non cadono
		local st = { at = G.pos(e) + UP * 8, flash = false }
		S.loop(function(dt, t)
			if not back.Parent then
				return false
			end
			if e.alive then
				st.at = G.pos(e) + UP * 8
			end
			local cf = CFrame.lookAt(st.at, st.at - d)
			back.CFrame = cf
			back.Color = (st.flash and math.floor(t * 10) % 2 == 0) and Color3.fromRGB(200, 40, 60) or FRAME
			for i = 1, 3 do
				local n = notches[i]
				if not n.free then
					n.p.CFrame = cf * CFrame.new((i - 2) * 2, 0, -0.1)
				end
			end
			return u.alive
		end, L)
		S.say(back, "FORZA AL MASSIMO!", cA, 0.6)
		-- una tacca: avviso a terra sotto di lui, poi il blocco cade (dalla destra alla sinistra)
		local function drop(i, t0, dmg)
			local P
			S.seq({
				{ t0, function()
					if not (u.alive and e.alive) then
						return
					end
					P = S.ground(G.pos(e))
					S.warn(P, 2.8, 0.55, c)
					local n = notches[4 - i]
					n.free = true
					n.p.Size = Vector3.new(2.6, 1.6, 1.2)
					local from = n.p.Position
					S.anim(0.55, function(a)
						if n.p.Parent then
							n.p.CFrame = CFrame.new(from:Lerp(P + UP * 0.8, a * a)) * CFrame.Angles(0, a * 3, a * 2)
						end
					end, function()
						S.fade(n.p, 0.3)
					end)
				end },
				{ t0 + 0.55, function()
					if not (P and u.alive) then
						return
					end
					S.show("label", P + UP * 5, { tx = "TUNK!", c = cA, size = 0.8 + i * 0.15 })
					S.fx("thud", { pos = P, r = 2.5 })
					S.hit(u, P, 2.8, dmg * k, { knock = 4, slow = 1, stun = (i == 3) and 0.6 or nil, fx = item.fx, bag = w })
				end },
			})
		end
		drop(1, 0.5, 3)
		drop(2, 1.0, 3)
		drop(3, 1.5, 5)
		S.seq({
			{ 2.15, function()
				st.flash = true
				S.say(back, "VUOTA!", Color3.fromRGB(200, 40, 60), 0.6)
				if e.alive then
					S.status(e, "slow", 1.5, 0.5, u)
				end
			end },
			{ 2.5, function()
				S.fade(back, 0.3)
				if u.alive then
					S.say(u.model, "TUTTA LA SUA FORZA... SPARITA!", cB, 0.6)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() - (w.debT or -10) < 3 then
				return
			end
			w.debT = G.now()
			drain(ps, item, w)
		end,
	}
end
