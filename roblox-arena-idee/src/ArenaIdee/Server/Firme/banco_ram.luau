-- BANCO DI RAM (stella O, buff): corri e salti come un pc nuovo, come sempre. In piu' sotto il nemico si
-- apre uno SLOT della scheda madre con le due levette bianche spalancate (e' l'avviso), e dall'alto arriva un
-- banco di RAM gigante di taglio: "INSERISCI MEMORIA..." e giu'! "CLIC-CLAC!", le levette si chiudono e lo
-- stordiscono. I chip neri si accendono uno a uno, "+1 GB", "MEMORIA PIENA!"... e saltano via come popcorn.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(30, 110, 60)
	local GOLD = Color3.fromRGB(240, 195, 70)
	local CHIP = Color3.fromRGB(25, 25, 30)
	local WHITE = Color3.fromRGB(245, 245, 245)

	local function slot(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or GREEN
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, Color3.fromRGB(90, 255, 140))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local F = CFrame.lookAt(P, P + d)
		local L = 3.4
		local board = S.part({ size = Vector3.new(9, 2.6, 0.25), color = cB, mat = "SmoothPlastic", life = L })
		local pins = S.part({ size = Vector3.new(8.6, 0.3, 0.3), color = cG, mat = "Metal", life = L })
		local base = S.part({ size = Vector3.new(9.8, 0.7, 1), color = CHIP, life = L })
		local clips = {
			S.part({ size = Vector3.new(0.45, 1.8, 0.8), color = WHITE, life = L }),
			S.part({ size = Vector3.new(0.45, 1.8, 0.8), color = WHITE, life = L }),
		}
		local chips = {}
		for i = 1, 8 do
			chips[i] = S.part({ size = Vector3.new(0.8, 1.1, 0.2), color = CHIP, life = L })
		end
		local st = { h = 11, sink = 1.5, clip = 0, pop = false, spin = 0 }
		S.loop(function(dt)
			if not board.Parent then
				return false
			end
			st.spin = st.spin + dt
			local B = F * CFrame.new(0, st.h, 0)
			board.CFrame = B
			pins.CFrame = B * CFrame.new(0, -1.3, 0)
			base.CFrame = F * CFrame.new(0, 0.35 - st.sink, 0)
			for s = 1, 2 do
				local sg = (s == 1) and -1 or 1
				clips[s].CFrame = F * CFrame.new(sg * 5.1, 0.7 - st.sink, 0) * CFrame.Angles(0, 0, sg * st.clip) * CFrame.new(0, 0.9, 0)
			end
			if not st.pop then
				for i = 1, 8 do
					chips[i].CFrame = B * CFrame.new(-3.6 + (i - 1) * 1.03, 0.2, -0.2)
				end
			end
			return true
		end, L)
		-- lo slot sale da terra e le levette si spalancano
		S.anim(0.3, function(a)
			st.sink = 1.5 * (1 - S.ease.out(a))
			st.clip = 0.7 * a
		end)
		S.say(u.model, "SCARICO PIU' RAM!", cB, 0.8)
		S.warn(P, 4, 1.1, c)
		S.show("label", P + UP * 5, { tx = "INSERISCI MEMORIA...", c = cG, size = 0.8 })
		S.seq({
			{ 1.1, function()
				S.anim(0.12, function(a)
					st.h = 11 - 9.2 * a
				end, function()
					if not u.alive then
						return
					end
					st.clip = 0
					S.show("label", P + UP * 6, { tx = "CLIC-CLAC!", c = WHITE, size = 1.2 })
					S.shake(P, 0.5)
					S.hit(u, P, 4, 10 * k, { knock = 8, stun = 0.8, fx = item.fx, bag = bag })
				end)
			end },
			{ 1.8, function()
				S.say(P + UP * 7, "MEMORIA PIENA!", c, 0.8)
				S.warn(P, 6, 0.65, c)
			end },
			{ 2.45, function()
				if not (u.alive and board.Parent) then
					return
				end
				st.pop = true
				S.show("label", P + UP * 6, { tx = "TROPPI DATI!", c = cG, size = 1.1 })
				S.hit(u, P, 6, 5 * k, { knock = 20, up = 8, fx = item.fx, bag = bag })
				for i = 1, 8 do
					local ch = chips[i]
					local a = i * math.pi / 4
					S.fly(ch, ch.Position, S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 7) + UP * 0.3, 0.5, 4, function()
						S.fade(ch, 0.3)
					end)
				end
				S.fade(board, 0.5)
				S.fade(pins, 0.5)
				S.anim(0.4, function(a)
					st.sink = 1.5 * a
				end)
			end },
		})
		-- i chip si accendono uno alla volta
		for i = 1, 8 do
			G.after(1.3 + i * 0.08, function()
				if chips[i].Parent and not st.pop then
					chips[i].Color = c
					chips[i].Material = Enum.Material.Neon
					if i % 3 == 1 then
						S.show("label", chips[i].Position + UP * 2, { tx = "+1 GB", c = c, size = 0.6 })
					end
				end
			end, "banco_ram chip")
		end
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				slot(ps, item)
			end, "banco_ram")
		end,
	}
end
