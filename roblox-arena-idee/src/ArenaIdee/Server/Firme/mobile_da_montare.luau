-- MOBILE DA MONTARE (stella N, build): il fortino in kit si monta come sempre. In piu' davanti al nemico
-- atterra uno scatolone piatto, "FACILE, SONO TRE PASSAGGI!", e i pannelli volano fuori da soli e si
-- montano ATTORNO a lui: schienale, fianchi, ripiano e ante (il cerchio e' l'avviso). "CLAC!": le ante si
-- chiudono e lui e' dentro l'armadio. "UHM... E' AL CONTRARIO!": l'armadio si ribalta a testa in giu' con
-- lui dentro, atterra di botto e le ante si spalancano sputandolo fuori: "SBAM!". Montato... quasi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARD = Color3.fromRGB(190, 150, 100)
	local BEIGE = Color3.fromRGB(230, 215, 180)
	local W, D, H = 4.6, 4.6, 7

	-- pezzo: { misura, posto nel mobile, quando arriva }
	local PIECES = {
		{ Vector3.new(W, H, 0.3), CFrame.new(0, 0, D / 2), 0.6 },
		{ Vector3.new(0.3, H, D), CFrame.new(-W / 2, 0, 0), 0.75 },
		{ Vector3.new(0.3, H, D), CFrame.new(W / 2, 0, 0), 0.9 },
		{ Vector3.new(W, 0.3, D), CFrame.new(0, H / 2, 0), 1.05 },
		{ Vector3.new(W / 2, H, 0.2), nil, 1.2 },
		{ Vector3.new(W / 2, H, 0.2), nil, 1.2 },
	}

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cC = item.colors[1] or CARD
			local cW = item.colors[2] or BEIGE
			local c = G.fxColor(item.fx, cW)
			local L = 4
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local Bx = P - d * 5 + UP * 0.6
				local box = S.part({ size = Vector3.new(5, 1.2, 3.2), color = cC, mat = "Cardboard", life = L, cf = S.face(Bx + UP * 14, d) })
				S.fly(box, Bx + UP * 14, Bx, 0.3, 0)
				local C = P + UP * (H / 2)
				local st = { lift = 0, flip = 0, door = 0, a = {} }
				local parts = {}
				for i = 1, #PIECES do
					st.a[i] = 0
					parts[i] = S.part({ size = PIECES[i][1], color = (i >= 5) and cW or cW:Lerp(cC, 0.25), mat = "Wood", life = L, transp = 1 })
				end
				local startCF = S.face(Bx + UP * 0.8, d)
				S.loop(function()
					if not parts[1].Parent then
						return false
					end
					local F = CFrame.lookAt(C + UP * st.lift, C + UP * st.lift - d) * CFrame.Angles(0, 0, st.flip)
					for i = 1, #PIECES do
						local loc = PIECES[i][2]
						if i == 5 then
							loc = CFrame.new(-W / 2, 0, -D / 2) * CFrame.Angles(0, st.door, 0) * CFrame.new(W / 4, 0, 0)
						elseif i == 6 then
							loc = CFrame.new(W / 2, 0, -D / 2) * CFrame.Angles(0, -st.door, 0) * CFrame.new(-W / 4, 0, 0)
						end
						local a = st.a[i]
						if a > 0 then
							parts[i].Transparency = 0
							parts[i].CFrame = startCF:Lerp(F * loc, a) + UP * 5 * math.sin(a * math.pi)
						end
					end
					return S.alive(rec)
				end, L)
				S.say(Bx + UP * 3, "FACILE, SONO TRE PASSAGGI!", cC, 0.8)
				S.warn(P, 3.6, 1.0, c)
				st.door = 1.6
				for i = 1, #PIECES do
					G.after(PIECES[i][3], function()
						S.anim(0.3, function(a)
							st.a[i] = a
						end)
						if i <= 4 then
							S.show("label", Bx + UP * 4, { tx = "PANNELLO " .. string.char(64 + i), c = cC, size = 0.6 })
						end
					end, "mobile pezzo")
				end
				S.seq({
					{ 1.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fade(box, 0.4)
						S.anim(0.15, function(a)
							st.door = 1.6 * (1 - a)
						end)
						S.show("label", C + UP * 5, { tx = "CLAC!", c = cW, size = 1 })
						S.hit(u, P, 3.6, 7 * k, { knock = 0, stun = 1.3, fx = item.fx, bag = rec })
					end },
					{ 1.7, function()
						S.say(C + UP * 6, "UHM... E' AL CONTRARIO!", cC, 0.8)
						S.warn(P, 4.4, 0.8, c)
					end },
					{ 1.8, function()
						S.anim(0.5, function(a)
							st.flip = math.pi * S.ease.inOut(a)
							st.lift = 3 * math.sin(a * math.pi)
						end)
						S.shake(P, 1)
					end },
					{ 2.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.15, function(a)
							st.door = 2.2 * S.ease.back(a)
						end)
						S.show("label", C + UP * 6, { tx = "SBAM!", c = cC, size = 1.3 })
						S.hit(u, P, 4.4, 8 * k, { knock = 18, up = 20, fx = item.fx, bag = rec })
						S.fx("thud", { pos = P, r = 4 })
						S.show("props", P + UP * 2, { c = cW, n = 6, mode = "cube" })
					end },
					{ 2.9, function()
						S.say(C + UP * 4, "MONTATO... QUASI.", cC, 0.7)
					end },
					{ 3.3, function()
						for i = 1, #parts do
							S.fade(parts[i], 0.4)
						end
					end },
				})
			end, "mobile da montare")
		end,
	}
end
