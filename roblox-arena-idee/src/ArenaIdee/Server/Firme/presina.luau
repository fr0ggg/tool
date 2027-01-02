-- PRESINA (stella J, melee): i colpi col guantone da forno restano. Al primo colpo e poi ogni tre, sopra
-- il nemico compare una presina GIGANTE, a palmo in giu', e a terra si allarga la sua ombra (l'avviso).
-- Si scalda contando: "UNO..." (rossa), "DUE..." finta di scendere e risale: "SCHERZETTO!", e diventa
-- arancione. "TRE!": e' rovente e cala di colpo, "PAF!", lasciando per terra l'impronta bruciacchiata
-- che fuma.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(215, 40, 45)
	local WHITE = Color3.fromRGB(245, 240, 235)
	local HOT = Color3.fromRGB(255, 150, 40)

	local function manoCalda(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local red = item.colors[1] or RED
		local white = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, HOT)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 2.7
		-- la presina: palmo imbottito, pollice, polsino, e il bagliore del calore
		local palm = S.part({ size = Vector3.new(4.4, 1.4, 5), color = red, mat = "Fabric", life = L })
		local thumb = S.part({ size = Vector3.new(1.4, 1.2, 2.4), color = red, mat = "Fabric", life = L })
		local cuff = S.part({ size = Vector3.new(4.6, 1.6, 1.4), color = white, mat = "Fabric", life = L })
		local glow = S.part({ size = Vector3.new(4, 0.2, 4.6), color = c, neon = true, transp = 0.7, life = L })
		local shadow = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.5, 0.5), color = Color3.fromRGB(20, 20, 20), transp = 0.5, life = L })
		local st = { y = 14, heat = 0, r = 0.5 }
		S.loop(function(dt, t)
			if not (palm.Parent and u.alive) or st.gone then
				return false
			end
			local wig = math.sin(t * 9) * 0.12
			local base = S.face(P + UP * st.y, d) * CFrame.Angles(0, 0, wig)
			palm.CFrame = base * CFrame.new(0, 0.7, 0)
			thumb.CFrame = base * CFrame.new(2.6, 0.7, 0.6) * CFrame.Angles(0, -0.4, 0)
			cuff.CFrame = base * CFrame.new(0, 0.8, 3.1)
			glow.CFrame = base * CFrame.new(0, -0.05, 0)
			glow.Transparency = 0.7 - st.heat * 0.5
			palm.Color = red:Lerp(c, st.heat)
			thumb.Color = palm.Color
			if shadow.Parent then
				shadow.Size = Vector3.new(0.1, st.r * 2, st.r * 2)
				shadow.CFrame = CFrame.new(P + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return t < L
		end, L)
		S.anim(0.3, function(a)
			st.y = 14 - 6 * S.ease.out(a)
			st.r = 0.5 + 2.7 * a
		end)
		S.warn(P, 3.2, 1.6, c)
		S.seq({
			{ 0.25, function()
				S.say(palm, "UNO...", red, 0.5)
				S.anim(0.3, function(a)
					st.heat = 0.3 * a
				end)
			end },
			{ 0.75, function()
				S.say(palm, "DUE...", c, 0.5)
				S.anim(0.4, function(a)
					st.y = 8 - 4 * math.sin(a * math.pi)
					st.heat = 0.3 + 0.3 * a
				end, function()
					S.show("label", P + UP * 11, { tx = "SCHERZETTO!", c = white, size = 0.9 })
				end)
			end },
			{ 1.35, function()
				S.say(palm, "TRE!", c, 0.5)
				S.anim(0.3, function(a)
					st.heat = 0.6 + 0.4 * a
					st.y = 8 + a
				end)
				S.fx("aura", { c = c, model = palm, r = 3, time = 0.5 })
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				S.anim(0.12, function(a)
					st.y = 9 - 8.6 * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "PAF!", c = c, size = 1.4 })
					S.shake(P, 0.6)
					S.fx("blast", { c = c, pos = P + UP * 0.5, r = 3.5 })
					S.hit(u, P, 3.4, 10 * k, { knock = 10, up = 8, stun = 0.4, burn = 1.5, fx = item.fx, bag = w })
					-- l'impronta bruciacchiata che fuma
					if shadow.Parent then
						shadow.Color = Color3.fromRGB(40, 25, 15)
						shadow.Transparency = 0.2
					end
					S.show("smoke", P + UP * 0.5, { c = Color3.fromRGB(110, 105, 100), n = 4, r = 2.5 })
					S.anim(0.4, function(a)
						st.y = 0.4 + 7 * S.ease.out(a)
					end, function()
						st.gone = true
						S.fade(palm, 0.3)
						S.fade(thumb, 0.3)
						S.fade(cuff, 0.3)
						S.fade(glow, 0.3)
					end)
				end)
			end },
			{ 2.3, function()
				if shadow.Parent then
					S.fade(shadow, 0.35)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() - (w.manoT or -10) < 2.8 then
				return
			end
			w.manoT = G.now()
			manoCalda(ps, item, w)
		end,
	}
end
