-- GILET CATARIFRANGENTE (stella Q, buff): i colpi che ti rimbalzano addosso restano. In piu' dietro al
-- nemico sale un faro da cantiere che ti cerca: "CHI VA LA'?". Il fascio di luce ti trova e le strisce del
-- gilet si accendono fortissimo: "TI VEDO BENISSIMO!". Il gilet fa il suo lavoro alla perfezione: rimanda
-- la luce lungo la corsia accesa (l'avviso) dritta sul nemico, "RIFLESSO!", che resta abbagliato.
-- Il faro, sorpreso, si spegne: "VISTO? SICUREZZA PRIMA DI TUTTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 120, 20)
	local SILVER = Color3.fromRGB(235, 245, 255)
	local LAMP = Color3.fromRGB(255, 245, 190)
	local GREY = Color3.fromRGB(80, 85, 95)

	local function beam(p, a, b, w)
		local len = math.max(0.2, (b - a).Magnitude)
		p.Size = Vector3.new(w, w, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b + Vector3.new(0, 0, 0.001))
	end

	local function shine(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cO = item.colors[1] or ORANGE
		local c = G.fxColor(item.fx, SILVER)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = S.ground(P + d * 5 + side * 7)
		local L = 3.2
		local pole = S.part({ size = Vector3.new(0.6, 7, 0.6), color = GREY, mat = "Metal", life = L })
		local head = S.part({ size = Vector3.new(2.4, 1.8, 1), color = cO, life = L })
		local lens = S.part({ size = Vector3.new(2, 1.4, 0.2), color = LAMP, neon = true, life = L })
		local ray = S.part({ color = LAMP, neon = true, transp = 1, life = L })
		local back = S.part({ color = c, neon = true, transp = 1, life = L })
		local stripes = {
			S.part({ size = Vector3.new(2.3, 0.35, 0.15), color = SILVER, life = L }),
			S.part({ size = Vector3.new(2.3, 0.35, 0.15), color = SILVER, life = L }),
			S.part({ size = Vector3.new(0.35, 2.2, 0.15), color = SILVER, life = L }),
		}
		-- up = il faro che sale; aim = 0 guarda in aria, 1 guarda te; lit = strisce accese; on = faro acceso
		local st = { up = 0, aim = 0, lit = 0, rf = 0, on = true }
		S.loop(function(dt, t)
			if not pole.Parent then
				return false
			end
			if not u.root then
				return false
			end
			local top = Q + UP * (7.5 * st.up - 0.5)
			pole.CFrame = CFrame.new(top - UP * 3.5)
			local me = u.root.Position + UP * 0.3
			local look = (top + UP * 6 - side * 3):Lerp(me, st.aim)
			head.CFrame = CFrame.lookAt(top + UP * 0.9, look)
			lens.CFrame = head.CFrame * CFrame.new(0, 0, -0.55)
			ray.Transparency = st.on and (1 - 0.55 * st.up) or 1
			beam(ray, lens.Position, look, 1.2)
			local rc = u.root.CFrame
			stripes[1].CFrame = rc * CFrame.new(0, 0.6, -0.7)
			stripes[2].CFrame = rc * CFrame.new(0, -0.2, -0.7)
			stripes[3].CFrame = rc * CFrame.new(0, 0.2, 0.7)
			for i = 1, 3 do
				stripes[i].Material = (st.lit > 0.5 and math.floor(t * 10) % 2 == 0) and Enum.Material.Neon or Enum.Material.SmoothPlastic
			end
			back.Transparency = 1 - 0.6 * st.rf
			beam(back, me, me:Lerp(P + UP * 2.5, st.rf), 0.9)
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.up = S.ease.back(a)
		end)
		S.say(head, "CHI VA LA'?", LAMP, 0.7)
		S.seq({
			{ 0.4, function()
				S.anim(0.4, function(a)
					st.aim = S.ease.inOut(a)
				end)
			end },
			{ 0.85, function()
				st.lit = 1
				S.say(u.model, "TI VEDO BENISSIMO!", cO, 0.8)
				S.show("sparkle", G.pos(u) + UP * 2, { c = SILVER, n = 10 })
				P = S.ground(e.alive and G.pos(e) or P)
				local mid = (S.ground(G.pos(u)) + P) / 2 + UP * 0.08
				S.part({ size = Vector3.new(2.6, 0.1, (P - S.ground(G.pos(u))).Magnitude), cf = CFrame.lookAt(mid, P + UP * 0.08), color = c, neon = true, transp = 0.6, life = 0.9 })
				S.warn(P, 3.6, 0.9, c)
				S.anim(0.85, function(a)
					st.rf = a * 0.35
				end)
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				st.rf = 1
				S.show("label", P + UP * 6, { tx = "RIFLESSO!", c = c, size = 1.3 })
				S.show("flash", P, { c = Color3.new(1, 1, 1), r = 9 })
				S.flash(P, SILVER, 5)
				S.hit(u, P, 3.6, 9 * k, { knock = 16, stun = 0.9, fx = item.fx, bag = bag })
			end },
			{ 2.2, function()
				st.on = false
				st.rf = 0
				lens.Color = GREY
				lens.Material = Enum.Material.SmoothPlastic
				S.say(head, "VISTO? SICUREZZA PRIMA DI TUTTO!", cO, 0.8)
			end },
			{ 2.8, function()
				for _, p in ipairs({ pole, head, lens, ray, back, stripes[1], stripes[2], stripes[3] }) do
					S.fade(p, 0.3)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				shine(ps, item)
			end, "gilet_catarifrangente")
		end,
	}
end
