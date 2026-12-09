-- TRIBUNALE (stella J, strike): dietro al nemico spunta dal pavimento il bancone del giudice, con sopra
-- un MARTELLETTO enorme: "SILENZIO IN AULA!". Tu alzi la mano e lanci un cartello: "OBIEZIONE!", che gli
-- cade addosso di piatto. "ACCOLTA!": il martelletto si alza e batte tre volte sul cerchio dove sta il
-- nemico, "TOC!", "TOC!"... e l'ultimo colpo, il piu' forte: "CASO CHIUSO!", lo lascia stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(95, 60, 35)
	local GOLD = Color3.fromRGB(235, 190, 70)
	local CARD = Color3.fromRGB(250, 240, 210)
	local KNOCKS = { { 1.75, 3, "TOC!" }, { 2.35, 3, "TOC!" }, { 3.05, 8, "CASO CHIUSO!" } }

	local function court(rec)
		local u = S.owner(rec)
		if not (u and u.alive and S.alive(rec)) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or GOLD)
		local cW = item.colors[1] or WOOD
		local e = S.enemy(u, 70)
		local P = e and S.ground(G.pos(e)) or S.front(u, 14, rec.ps.aim)
		local dir = G.flatDir(G.pos(u), P)
		local B = S.ground(P + dir * 6.5)
		local bcf = S.face(B, -dir)
		-- il bancone sale dal pavimento
		local bench = S.part({ size = Vector3.new(6, 4, 2.4), color = cW, mat = "Wood", life = 4.4 })
		local trim = S.part({ size = Vector3.new(6.3, 0.4, 2.7), color = c, mat = "Metal", life = 4.4 })
		local handle = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.6, 0.6), color = cW, mat = "Wood", life = 4.4 })
		local head = S.part({ shape = "Cylinder", size = Vector3.new(3.2, 1.8, 1.8), color = cW, mat = "Wood", life = 4.4 })
		local pivot = B + UP * 4.6
		local strike = P + UP * 1.2
		local v = strike - pivot
		local L = v.Magnitude
		local phi1 = math.atan2(v.Unit:Dot(-dir), v.Unit:Dot(UP))
		local st = { phi = -0.3, y = -4 }
		local function put()
			if not bench.Parent then
				return
			end
			bench.CFrame = bcf * CFrame.new(0, 2 + st.y, 0)
			trim.CFrame = bcf * CFrame.new(0, 4.1 + st.y, 0)
			local pv = pivot + UP * st.y
			local d = UP * math.cos(st.phi) + (-dir) * math.sin(st.phi)
			local hp = pv + d * L
			handle.Size = Vector3.new(L, 0.6, 0.6)
			handle.CFrame = CFrame.lookAt((pv + hp) / 2, hp) * CFrame.Angles(0, math.pi / 2, 0)
			head.CFrame = CFrame.lookAt(hp, hp + d) * CFrame.Angles(0, 0, math.pi / 2)
		end
		put()
		S.fx("uproot", { pos = B, r = 4 })
		S.anim(0.45, function(a)
			st.y = -4 * (1 - S.ease.out(a))
			put()
		end)
		S.say(trim, "SILENZIO IN AULA!", c, 0.9)
		-- il cartello OBIEZIONE
		S.warn(P, 4, 1.0, c)
		local from = G.pos(u) + UP * 3
		local card = S.part({ size = Vector3.new(4.6, 2.4, 0.3), color = CARD, life = 2.2, cf = CFrame.new(from) })
		S.say(u.model, "OBIEZIONE!", c, 0.9)
		S.say(card, "OBIEZIONE!", Color3.fromRGB(200, 40, 40), 1.6)
		S.fly(card, from, P + UP * 0.3, 0.95, 7, nil, 1.25)
		S.seq({
			{ 1.0, function()
				if not (u.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 5, { tx = "SBAM!", c = CARD, size = 1 })
				S.hit(u, P, 4, 5 * k, { knock = 6, slow = 1.5, fx = item.fx, bag = rec })
				S.say(trim, "ACCOLTA!", c, 0.8)
				S.fade(card, 0.6)
			end },
		})
		-- tre colpi di martelletto: si alza (avviso), poi cala sul cerchio
		for i = 1, #KNOCKS do
			local kn = KNOCKS[i]
			local big = (i == #KNOCKS)
			G.after(kn[1] - 0.6, function()
				if not (u.alive and S.alive(rec)) then
					return
				end
				S.warn(P, big and 4.5 or 3.5, 0.6, big and Color3.fromRGB(255, 70, 50) or c)
				local p0 = st.phi
				S.anim(0.45, function(a)
					st.phi = p0 + (-0.5 - p0) * S.ease.out(a)
					put()
				end)
			end, "tribunale su")
			G.after(kn[1] - 0.12, function()
				S.anim(0.12, function(a)
					st.phi = -0.5 + (phi1 + 0.5) * a * a
					put()
				end)
			end, "tribunale giu")
			G.after(kn[1], function()
				if not (u.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * (5 + i), { tx = kn[3], c = big and Color3.fromRGB(255, 80, 60) or c, size = big and 1.4 or 1 })
				S.shake(P, big and 1.3 or 0.6)
				S.fx(big and "quake" or "thud", { pos = P, r = big and 6 or 4 })
				S.hit(u, P, big and 4.5 or 3.5, kn[2] * k, { knock = big and 25 or 4, stun = big and 1 or nil, fx = item.fx, bag = rec })
			end, "tribunale toc")
		end
		G.after(3.5, function()
			S.fade(bench, 0.5)
			S.fade(trim, 0.5)
			S.fade(handle, 0.5)
			S.fade(head, 0.5)
		end, "tribunale via")
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			S.seq({ { 0.2, function()
				court(rec)
			end } })
		end,
	}
end
