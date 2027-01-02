-- ALBERO MAESTRO (stella P, strike): l'albero che crolla sui nemici resta. In piu' accanto al nemico spunta
-- un secondo albero maestro con la vela e la COFFA in cima. Dalla coffa esce un cannocchiale, "NEMICO A
-- DRITTA!", che si allunga pezzo dopo pezzo fino a lui e gli da' due colpetti in testa, "TOC!", "TOC!" (il
-- cerchio e' l'avviso). Poi "GIU' LE VELE!": l'albero si inclina e crolla lungo la striscia segnata.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 55)
	local SAIL = Color3.fromRGB(245, 242, 230)
	local BRASS = Color3.fromRGB(215, 170, 70)
	local H = 13

	local function bar(p, a, b, w)
		local len = (b - a).Magnitude
		if len < 0.05 then
			return
		end
		p.Size = Vector3.new(len, w, w)
		p.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.3
			rec.expires = G.now() + 4.3
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WOOD
			local cS = item.colors[2] or SAIL
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 80))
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
				local M = S.ground(P - side * 7)
				local L = 3.9
				local pole = S.part({ size = Vector3.new(0.8, H, 0.8), color = cW, mat = "Wood", life = L })
				local yard = S.part({ size = Vector3.new(7, 0.4, 0.4), color = cW, mat = "Wood", life = L })
				local sail = S.part({ size = Vector3.new(6.4, 5, 0.15), color = cS, life = L })
				local nest = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 2.6, 2.6), color = cW, mat = "Wood", life = L })
				local segs = {}
				for i = 1, 3 do
					segs[i] = S.part({ color = (i == 1) and BRASS or Color3.fromRGB(70, 50, 35), mat = "Metal", transp = 1, life = L })
				end
				local st = { sink = H, tilt = 0, ext = 0, scope = true }
				S.loop(function(dt, t)
					if not pole.Parent then
						return false
					end
					local F = CFrame.fromMatrix(M, d, UP) * CFrame.Angles(st.tilt, 0, 0) * CFrame.new(0, -st.sink, 0)
					pole.CFrame = F * CFrame.new(0, H / 2, 0)
					yard.CFrame = F * CFrame.new(0, 9.5, 0)
					sail.CFrame = F * CFrame.new(0, 6.9, 0.1) * CFrame.Angles(math.sin(t * 2) * 0.08, 0, 0)
					nest.CFrame = F * CFrame.new(0, H - 0.4, 0) * CFrame.Angles(0, 0, math.pi / 2)
					if st.scope and st.ext > 0.02 then
						local N = (F * CFrame.new(0, H, 0.8)).Position
						local T = P + UP * 3.2
						local tip = N:Lerp(T, st.ext)
						local w = { 0.7, 0.55, 0.4 }
						for i = 1, 3 do
							segs[i].Transparency = 0
							bar(segs[i], N:Lerp(tip, (i - 1) / 3), N:Lerp(tip, i / 3) + (tip - N).Unit * 0.2, w[i])
						end
					end
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					st.sink = H * (1 - S.ease.back(a))
				end)
				S.seq({
					{ 0.45, function()
						S.say(M + UP * (H + 3), "NEMICO A DRITTA!", BRASS, 0.8)
						S.anim(0.4, function(a)
							st.ext = 0.12 + 0.5 * S.ease.out(a)
						end)
						S.show("sparkle", M + UP * H, { c = BRASS, n = 6 })
						S.warn(P, 3.2, 0.75, c)
					end },
				})
				-- due colpetti del cannocchiale
				for j = 1, 2 do
					local t0 = 0.6 + j * 0.6
					if j == 2 then
						G.after(t0 - 0.55, function()
							S.warn(P, 3.2, 0.55, c)
						end, "albero avviso")
					end
					G.after(t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.08, function(a)
							st.ext = 0.62 + 0.38 * a
						end, function()
							S.show("label", P + UP * 6, { tx = "TOC!", c = BRASS, size = 1 })
							S.hit(u, P, 3.2, 4 * k, { knock = 4, stun = 0.4, fx = item.fx, bag = rec })
							S.anim(0.2, function(a)
								st.ext = 1 - 0.38 * a
							end)
						end)
					end, "albero toc")
				end
				-- il crollo lungo la striscia
				local tipEnd = M + side * (H + 0.5)
				S.seq({
					{ 2.0, function()
						S.anim(0.3, function(a)
							st.ext = 0.62 * (1 - a)
						end, function()
							st.scope = false
							for i = 1, 3 do
								S.fade(segs[i], 0.1)
							end
						end)
						S.say(M + UP * (H + 3), "GIU' LE VELE!", cS, 0.7)
						S.part({ size = Vector3.new(3.4, 0.12, H), cf = CFrame.lookAt((M + tipEnd) / 2 + UP * 0.1, tipEnd + UP * 0.1), color = c, neon = true, transp = 0.5, life = 0.9 })
						S.warn(P, 4, 0.9, c)
						S.anim(0.9, function(a)
							st.tilt = 0.25 * a + 1.32 * a * a * a * a
						end)
					end },
					{ 2.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("thud", { pos = P, r = 5 })
						S.shake(P, 0.6)
						S.show("label", P + UP * 6, { tx = "CRAAAC!", c = cW, size = 1.3 })
						S.line(u, M + side * 2, tipEnd, 2.2, 10 * k, { knock = 20, up = 8, stun = 0.5, fx = item.fx, bag = rec })
					end },
					{ 3.4, function()
						for _, p in ipairs({ pole, yard, sail, nest }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "albero_maestro")
		end,
	}
end
