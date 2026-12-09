-- ASSE DEL PIRATA (stella P, trap): la trappola che spedisce lontanissimo resta. In piu' sotto il nemico
-- spunta un'ASSE da tuffi di legno, con una piscinetta blu proprio in fondo. Rullo di tamburo "TRRRR...",
-- l'asse si piega sotto i suoi piedi (il cerchio e' l'avviso) e "BOING!": lo sbalza in un tuffo a candela
-- dritto nella piscina, "SPLASH!". Dal bordo spuntano tre palette dei giudici: "9!", "9!", "10!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(165, 115, 65)
	local WATER = Color3.fromRGB(60, 160, 235)
	local WHITE = Color3.fromRGB(245, 245, 250)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WOOD
			local cD = item.colors[2] or Color3.fromRGB(110, 75, 40)
			local c = G.fxColor(item.fx, WATER)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.8
				local B = P - d * 4.5
				local Q = S.ground(P + d * 9)
				local block = S.part({ size = Vector3.new(3, 1.6, 2), cf = S.face(B + UP * 0.4, d), color = cD, mat = "Wood", life = L })
				local plank = S.part({ size = Vector3.new(2.6, 0.35, 9), color = cW, mat = "Wood", life = L })
				local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 9, 9), cf = CFrame.new(Q + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2), color = WHITE, life = L })
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.55, 8, 8), cf = CFrame.new(Q + UP * 0.22) * CFrame.Angles(0, 0, math.pi / 2), color = c, transp = 0.25, mat = "Glass", life = L })
				local paddles = {}
				for i = 1, 3 do
					paddles[i] = {
						stick = S.part({ size = Vector3.new(0.25, 3, 0.25), color = cD, life = L }),
						board = S.part({ size = Vector3.new(1.8, 1.6, 0.2), color = WHITE, life = L }),
						y = -4,
					}
				end
				local st = { ang = 0, wob = 0 }
				local hinge = S.face(B + UP * 1.3, d)
				S.loop(function(dt, t)
					if not plank.Parent then
						return false
					end
					local a = st.ang + math.sin(t * 30) * 0.06 * st.wob
					plank.CFrame = hinge * CFrame.Angles(a, 0, 0) * CFrame.new(0, 0, -4.5)
					for i = 1, 3 do
						local pd = paddles[i]
						local at = S.face(Q + d * 5 + side * (i - 2) * 2.6 + UP * pd.y, -d)
						pd.stick.CFrame = at
						pd.board.CFrame = at * CFrame.new(0, 2.2, 0)
					end
					return S.alive(rec)
				end, L)
				S.say(B + UP * 4, "TRRRR...", cD, 0.9)
				S.warn(P, 4, 0.95, c)
				-- l'asse si carica piegandosi sotto di lui
				S.anim(0.85, function(a)
					st.ang = -0.22 * S.ease.inOut(a)
					st.wob = a
				end)
				S.seq({
					{ 0.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.wob = 0
						S.anim(0.3, function(a)
							st.ang = -0.22 + 0.5 * S.ease.elastic(a) - 0.28 * a
						end)
						S.show("label", P + UP * 6, { tx = "BOING!", c = cW, size = 1.2 })
						S.hit(u, P - d * 2.5, 4.5, 6 * k, { knock = 26, up = 34, fx = item.fx, bag = rec })
						S.warn(Q, 4.5, 0.75, c)
					end },
					{ 1.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", Q + UP * 6, { tx = "SPLASH!", c = c, size = 1.4 })
						S.fx("geyser", { c = c, pos = Q, r = 4 })
						S.show("ring", Q, { c = c, c2 = WHITE, r = 6, n = 3 })
						S.hit(u, Q, 4.5, 8 * k, { knock = 8, slow = 1.5, fx = item.fx, bag = rec })
					end },
					{ 2.1, function()
						local votes = { "9!", "9!", "10!" }
						for i = 1, 3 do
							local pd = paddles[i]
							G.after((i - 1) * 0.2, function()
								S.anim(0.25, function(a)
									pd.y = -4 + 4.4 * S.ease.back(a)
								end)
								S.show("label", Q + d * 5 + side * (i - 2) * 2.6 + UP * 4.5, { tx = votes[i], c = (i == 3) and Color3.fromRGB(255, 200, 40) or WHITE, size = 0.9 })
							end, "asse_pirata voti")
						end
					end },
					{ 2.9, function()
						S.say(Q + UP * 3, "TUFFO PERFETTO!", c, 0.7)
						S.show("confetti", Q + UP * 4, { c = c, c2 = WHITE, n = 14 })
					end },
					{ 3.3, function()
						for _, p in ipairs({ block, plank, rim, pool }) do
							S.fade(p, 0.4)
						end
						for i = 1, 3 do
							S.fade(paddles[i].stick, 0.4)
							S.fade(paddles[i].board, 0.4)
						end
					end },
				})
			end, "asse_pirata")
		end,
	}
end
