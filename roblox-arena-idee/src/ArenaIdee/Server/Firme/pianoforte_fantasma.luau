-- PIANOFORTE FANTASMA (stella L, build): il pianoforte che suona da solo e stordisce resta. In piu' il
-- fantasmino pianista si prepara a suonare... ma lo SGABELLO girevole scappa via! "EHI! IL MIO SGABELLO!".
-- Lo sgabello saltella verso il nemico a tempo di accordo, "DO!", "MI!", e ogni salto ha il suo cerchio
-- d'avviso dove atterra. Al "SOL!" gli piomba addosso e gira come una trottola, stordendolo; poi sparisce
-- in uno sbuffo e il fantasmino sbuffa: "SUONERO' IN PIEDI...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GHOST = Color3.fromRGB(240, 248, 255)
	local BLACK = Color3.fromRGB(20, 20, 25)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cK = item.colors[1] or Color3.fromRGB(25, 25, 30)
			local cS = item.colors[3] or Color3.fromRGB(150, 210, 255)
			local c = G.fxColor(item.fx, cS)
			local L = 4.3
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (spot + dir * 12))
				local side = Vector3.new(-dir.Z, 0, dir.X)
				local O = S.ground(spot + side * 3)
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local ok, stool = pcall(S.prop, "chair", "stool", { cK, cS, cK }, 2.2)
				if not ok or not stool then
					stool = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 1.8, 1.8), color = cK })
				end
				S.remove(stool, L)
				S.place(stool, S.face(O + UP * 1.1, d))
				-- il fantasmino pianista
				local G0 = S.ground(spot - side * 1.5) + UP * 3.2
				local gh = S.part({ shape = "Ball", size = Vector3.new(1.8, 2.2, 1.8), color = GHOST, transp = 0.15, life = L, cf = CFrame.new(G0) })
				S.part({ shape = "Ball", size = Vector3.new(0.35, 0.6, 0.2), color = BLACK, life = L, cf = S.face(G0, d) * CFrame.new(-0.35, 0.3, -0.85) })
				S.part({ shape = "Ball", size = Vector3.new(0.35, 0.6, 0.2), color = BLACK, life = L, cf = S.face(G0, d) * CFrame.new(0.35, 0.3, -0.85) })
				S.say(gh, "EHI! IL MIO SGABELLO!", cS, 1)
				local cur = O
				local function hop(to, word, r, dmg, opts, last)
					local from = cur
					S.warn(to, r, 0.6, c)
					S.anim(0.6, function(a)
						if stool.Parent then
							local p = from:Lerp(to, a) + UP * (1.1 + (last and 7 or 4) * 4 * a * (1 - a))
							S.place(stool, S.face(p, d) * CFrame.Angles(0, a * math.pi * 2, 0))
						end
					end, function()
						cur = to
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", to + UP * 5, { tx = word, c = cS, size = last and 1.4 or 1 })
						S.show("glyphs", to + UP * 3, { tx = "♪♫", c = cS, n = last and 10 or 4 })
						S.fx("thud", { pos = to, r = r })
						S.hit(u, to, r, dmg * k, opts)
						if last and stool.Parent then
							S.warn(to, r, 0.55, c)
							S.spin(stool, 4, 0.9)
						end
					end)
				end
				S.seq({
					{ 0.3, function()
						hop(O:Lerp(P, 0.4), "DO!", 3.5, 3, { knock = 6, fx = item.fx, bag = rec }, false)
					end },
					{ 1.0, function()
						hop(O:Lerp(P, 0.75), "MI!", 3.5, 3, { knock = 6, fx = item.fx, bag = rec }, false)
					end },
					{ 1.7, function()
						hop(P, "SOL!", 4, 9, { knock = 14, up = 8, stun = 0.8, fx = item.fx, bag = rec }, true)
					end },
					{ 2.85, function()
						if S.alive(rec) and u.alive then
							S.show("label", P + UP * 6, { tx = "GIRA-GIRA!", c = cS, size = 1 })
							S.hit(u, P, 4, 3 * k, { knock = 18, fx = item.fx, bag = rec })
						end
					end },
					{ 3.4, function()
						if stool.Parent then
							S.fx("poof", { c = cS, pos = P + UP, r = 2.5 })
							S.fade(stool, 0.3)
						end
						if gh.Parent then
							S.say(gh, "SUONERO' IN PIEDI...", cS, 0.9)
						end
					end },
				})
			end, "pianoforte sgabello")
		end,
	}
end
