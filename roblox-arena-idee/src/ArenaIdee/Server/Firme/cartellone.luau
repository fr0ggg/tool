-- CARTELLONE (stella J, colpo): da terra si alza un cartellone pubblicitario sui suoi due pali... che sono
-- gambe! Va incontro al nemico a saltelli, e a ogni salto il manifesto cambia colore e urla un'offerta:
-- "SALDI!", "SCONTI!", "ULTIMO GIORNO!". Arrivato, il rettangolo per terra si accende e il cartellone gli
-- crolla addosso di faccia: "SPLAT!", piatto come un francobollo. Poi si rialza di scatto e lo spazza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(150, 155, 165)
	local POSTERS = {
		{ "SALDI!", Color3.fromRGB(255, 80, 70) },
		{ "SCONTI!", Color3.fromRGB(70, 170, 255) },
		{ "ULTIMO GIORNO!", Color3.fromRGB(255, 210, 50) },
	}

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.3)
			local frameC = item.colors[3] or STEEL
			local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(80, 170, 255))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local Wd, Ht, LEG = 9 * sz, 6 * sz, 3 * sz
				local L = 3.8
				local panel = S.part({ size = Vector3.new(Wd, Ht, 0.5), color = item.colors[1] or Color3.new(1, 1, 1), life = L })
				local poster = S.part({ size = Vector3.new(Wd - 0.8, Ht - 0.8, 0.1), color = POSTERS[1][2], life = L })
				local legA = S.part({ size = Vector3.new(0.5, LEG, 0.5), color = frameC, mat = "Metal", life = L })
				local legB = S.part({ size = Vector3.new(0.5, LEG, 0.5), color = frameC, mat = "Metal", life = L })
				local st = { base = P - d * 11, fall = 0, hop = 0, step = 0 }
				local function draw()
					-- il cartellone guarda il nemico; "fall" lo fa ruotare in avanti attorno al piede
					local root = S.face(st.base + UP * st.hop, d) * CFrame.Angles(-st.fall * math.pi / 2, 0, 0)
					local sw = math.sin(st.step) * 0.35 * (1 - st.fall)
					legA.CFrame = root * CFrame.new(-Wd * 0.3, LEG / 2, 0) * CFrame.Angles(sw, 0, 0)
					legB.CFrame = root * CFrame.new(Wd * 0.3, LEG / 2, 0) * CFrame.Angles(-sw, 0, 0)
					panel.CFrame = root * CFrame.new(0, LEG + Ht / 2, 0)
					poster.CFrame = panel.CFrame * CFrame.new(0, 0, -0.3)
				end
				S.loop(function()
					if not (panel.Parent and S.alive(rec)) then
						return false
					end
					draw()
					return true
				end, L)
				S.fx("uproot", { pos = st.base, r = 3 })
				-- tre saltelli verso il nemico
				for i = 1, 3 do
					G.after(0.15 + (i - 1) * 0.4, function()
						if not (S.alive(rec) and panel.Parent) then
							return
						end
						local b0 = st.base
						local b1 = (i == 3) and (P - d * (LEG + 0.5)) or b0 + d * 3
						poster.Color = POSTERS[i][2]
						S.say(panel, POSTERS[i][1], POSTERS[i][2], 0.5)
						S.anim(0.32, function(a)
							st.base = b0:Lerp(b1, a)
							st.hop = 2.2 * 4 * a * (1 - a)
							st.step = (i + a) * math.pi
						end, function()
							st.hop = 0
							S.fx("thud", { pos = st.base, r = 1.5 })
						end)
					end, "cartellone salto")
				end
				local Fc = P + d * (Ht / 2 - 0.5)
				G.after(1.1, function()
					if S.alive(rec) and u.alive then
						S.warn(Fc, Ht * 0.65, 0.75, c)
						S.say(P + UP * 10, "OFFERTA SCHIACCIANTE!", c, 0.7)
					end
				end, "cartellone avviso")
				G.after(1.85, function()
					if not (S.alive(rec) and u.alive and panel.Parent) then
						return
					end
					S.anim(0.3, function(a)
						st.fall = a * a
					end, function()
						if not u.alive then
							return
						end
						S.show("label", Fc + UP * 5, { tx = "SPLAT!", c = poster.Color, size = 1.4 })
						S.fx("quake", { pos = Fc, r = 6 })
						S.shake(Fc, 0.7)
						local _, list = S.hit(u, Fc, Ht * 0.65, 9 * k, { knock = 0, stun = 1, fx = item.fx, bag = rec })
						for j = 1, #(list or {}) do
							S.status(list[j].u, "shrink", 1)
						end
						S.warn(Fc, Ht * 0.7, 0.6, Color3.new(1, 1, 1))
					end)
				end, "cartellone crollo")
				-- si rialza di scatto: lo spazza via
				G.after(2.75, function()
					if not (S.alive(rec) and u.alive and panel.Parent) then
						return
					end
					S.say(panel, "ARRIVEDERCI!", c, 0.6)
					S.anim(0.25, function(a)
						st.fall = 1 - S.ease.back(a) * 0.9
					end)
					S.hit(u, Fc, Ht * 0.7, 4 * k, { knock = 45, up = 10, fx = item.fx, bag = rec })
					G.after(0.45, function()
						S.fade(panel, 0.4)
						S.fade(poster, 0.4)
						S.fade(legA, 0.4)
						S.fade(legB, 0.4)
					end, "cartellone via")
				end, "cartellone rialzo")
			end, "cartellone")
		end,
	}
end
