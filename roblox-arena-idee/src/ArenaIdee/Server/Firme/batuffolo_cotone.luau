-- BATUFFOLO DI COTONE (stella S, throw): il batuffolo morbido che fa addormentare resta. In piu' un batuffolo
-- vola alle spalle del nemico e gli si attacca come una CODINA DI CONIGLIO, "CODINA!", mentre sulla testa gli
-- spuntano due orecchie di cotone. Da quel momento non riesce a smettere di saltellare: "HOP!" "HOP!" "HOP!",
-- ogni salto piu' alto del precedente (prima di ogni salto si accende il cerchio), fino al gran "HOOOP!".
-- Quando atterra e' cosi' stanco che si addormenta li', tra i fiocchi: "...NANNA". E la codina fa "PUF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COTTON = Color3.fromRGB(252, 252, 255)
	local PINK = Color3.fromRGB(255, 190, 210)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				if not e then
					return
				end
				local k = S.mul(item)
				local cC = item.colors[1] or COTTON
				local c = G.fxColor(item.fx, PINK)
				local L = 3.8
				local P = S.ground(G.pos(e))
				local tail = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = cC, mat = "Fabric", life = L })
				local ears = {}
				for i = 1, 2 do
					ears[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 2, 0.6), color = cC, mat = "Fabric", transp = 1, life = L })
				end
				-- stuck = la codina e' attaccata; ear = quanto sono uscite le orecchie
				local st = { stuck = false, ear = 0 }
				S.loop(function(dt, t)
					if not tail.Parent then
						return false
					end
					if st.stuck and e.alive then
						local ep = G.pos(e)
						local d = G.flatDir(G.pos(u), ep)
						if d.Magnitude < 0.1 then
							d = Vector3.new(0, 0, -1)
						end
						local side = Vector3.new(-d.Z, 0, d.X)
						tail.CFrame = CFrame.new(ep + d * 1 + UP * (-0.4 + math.sin(t * 14) * 0.1))
						for i = 1, 2 do
							local s = (i == 1) and 1 or -1
							ears[i].Transparency = 1 - st.ear
							ears[i].CFrame = CFrame.new(ep + UP * (2.6 + st.ear) + side * 0.45 * s) * CFrame.Angles(math.sin(t * 9 + i) * 0.25, 0, s * 0.25)
						end
					end
					return S.alive(rec)
				end, L)
				S.warn(P, 3.5, 0.7, c)
				local behind = P + G.flatDir(G.pos(u), P) * 1 + UP * 0.5
				S.fly(tail, G.pos(u) + UP * 2, behind, 0.5, 5, nil, 2)
				local hops = { 0, 0, 0 }
				S.seq({
					{ 0.5, function()
						st.stuck = true
						S.anim(0.25, function(a)
							st.ear = S.ease.back(a)
						end)
						S.show("label", P + UP * 6, { tx = "CODINA!", c = c, size = 0.9 })
					end },
					{ 0.7, function()
						if S.alive(rec) and u.alive then
							S.hit(u, P, 3.5, 2 * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
						end
					end },
				})
				for i = 1, 3 do
					local tw = 0.6 + (i - 1) * 0.55
					G.after(tw, function()
						if S.alive(rec) and u.alive and e.alive then
							hops[i] = S.ground(G.pos(e))
							S.warn(hops[i], 3, 0.5, c)
						end
					end, "codina avviso")
					G.after(tw + 0.5, function()
						local H = hops[i]
						if not (S.alive(rec) and u.alive and H ~= 0) then
							return
						end
						S.show("label", H + UP * (5 + i), { tx = "HOP!", c = cC, size = 0.6 + i * 0.2 })
						S.show("props", H, { c = cC, n = 4, mode = "ball" })
						S.hit(u, H, 3, 2.5 * k, { knock = 3, up = 12 + i * 4, fx = item.fx, bag = rec })
					end, "codina salto")
				end
				local last
				G.after(2.3, function()
					if S.alive(rec) and u.alive and e.alive then
						last = S.ground(G.pos(e))
						S.warn(last, 3.5, 0.6, c)
						S.say(last + UP * 6, "NON RIESCO A FERMARMI!", PINK, 0.6)
					end
				end, "codina carica")
				G.after(2.9, function()
					if not (S.alive(rec) and u.alive and last) then
						return
					end
					S.show("label", last + UP * 8, { tx = "HOOOP!", c = c, size = 1.4 })
					S.show("ring", last + UP, { c = cC, r = 5 })
					local n, list = S.hit(u, last, 3.5, 5 * k, { knock = 6, up = 28, fx = item.fx, bag = rec })
					for j = 1, #list do
						S.status(list[j].u, "sleep", 1.2, 1, u)
					end
					S.show("glyphs", last + UP * 2, { tx = "Zz", c = cC, n = 6, mode = "rise" })
				end, "codina hooop")
				G.after(3.35, function()
					if tail.Parent then
						S.say(tail, "...NANNA", cC, 0.6)
						S.fx("poof", { c = cC, pos = tail.Position, r = 2 })
						S.show("label", tail.Position + UP * 3, { tx = "PUF!", c = cC, size = 0.7 })
						S.fade(tail, 0.3)
						S.fade(ears[1], 0.3)
						S.fade(ears[2], 0.3)
					end
				end, "codina puf")
			end, "batuffolo_cotone")
		end,
	}
end
