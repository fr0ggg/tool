-- CAVALCAVIA (stella K, build): il ponte di cemento per scavalcare tutti resta. In piu' sopra il nemico
-- spunta il portale della SAGOMA LIMITE, quello a strisce gialle e nere che sta prima dei ponti, con il
-- cartello "ALT. MAX". La sbarra appesa alle catene scende piano piano a misurarlo (cerchio d'avviso)...
-- "TROPPO ALTO!": TUM! gli cala in testa. Poi risale e ricontrolla con due colpetti: "MISURATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(150, 150, 155)
	local YEL = Color3.fromRGB(250, 205, 30)
	local BLACK = Color3.fromRGB(25, 25, 25)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[1] or GREY
			local c = G.fxColor(item.fx, YEL)
			local L = 3.6
			local st = { P = nil, side = dir, rise = -11, bar = 8.4 }
			local post1 = S.part({ size = Vector3.new(0.7, 10, 0.7), color = cP, mat = "Concrete", life = L })
			local post2 = S.part({ size = Vector3.new(0.7, 10, 0.7), color = cP, mat = "Concrete", life = L })
			local beam = S.part({ size = Vector3.new(9.4, 0.8, 0.8), color = cP, mat = "Concrete", life = L })
			local sign = S.part({ size = Vector3.new(3.2, 1.2, 0.2), color = Color3.fromRGB(240, 240, 240), life = L })
			local mark = S.part({ size = Vector3.new(2.6, 0.5, 0.25), color = Color3.fromRGB(220, 40, 40), life = L })
			local bar = S.part({ size = Vector3.new(8, 0.6, 0.6), color = YEL, life = L })
			local ch1 = S.part({ size = Vector3.new(0.15, 1, 0.15), color = BLACK, mat = "Metal", life = L })
			local ch2 = S.part({ size = Vector3.new(0.15, 1, 0.15), color = BLACK, mat = "Metal", life = L })
			local stripes = {}
			for i = 1, 3 do
				stripes[i] = S.part({ size = Vector3.new(0.9, 0.65, 0.65), color = BLACK, life = L })
			end
			S.loop(function(dt, t)
				if not post1.Parent then
					return false
				end
				if not st.P then
					return true
				end
				local base = S.face(st.P + UP * st.rise, st.side)
				post1.CFrame = base * CFrame.new(-4.5, 5, 0)
				post2.CFrame = base * CFrame.new(4.5, 5, 0)
				beam.CFrame = base * CFrame.new(0, 10, 0)
				sign.CFrame = base * CFrame.new(0, 11.2, 0)
				mark.CFrame = base * CFrame.new(0, 11.2, -0.1)
				local sway = math.sin(t * 7) * 0.06
				local bcf = base * CFrame.new(0, st.bar, 0) * CFrame.Angles(0, 0, sway)
				bar.CFrame = bcf
				for i = 1, 3 do
					stripes[i].CFrame = bcf * CFrame.new(-2.6 + (i - 1) * 2.6, 0, 0)
				end
				local h = math.max(0.2, 9.6 - st.bar)
				ch1.Size = Vector3.new(0.15, h, 0.15)
				ch2.Size = Vector3.new(0.15, h, 0.15)
				ch1.CFrame = base * CFrame.new(-3, st.bar + h / 2, 0)
				ch2.CFrame = base * CFrame.new(3, st.bar + h / 2, 0)
				return true
			end, L)
			local function tum(y, dmg, opts, tx, size)
				local from = st.bar
				S.anim(0.12, function(a)
					st.bar = from + (y - from) * a * a
				end, function()
					if not (S.alive(rec) and u.alive and st.P) then
						return
					end
					S.show("label", st.P + UP * 7, { tx = tx, c = c, size = size })
					S.shake(st.P, 0.5)
					S.hit(u, st.P, 3.4, dmg * k, opts)
				end)
			end
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 55)
					local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.5 then
						d = dir
					end
					st.side = d
					st.P = P
					S.fx("build", { c = cP, pos = P, r = 4 })
					S.anim(0.35, function(a)
						st.rise = -11 * (1 - S.ease.back(a))
					end)
					S.say(P + UP * 13, "ALTEZZA MASSIMA!", c, 1)
					S.warn(P, 3.4, 1.15, c)
				end },
				{ 0.55, function()
					S.anim(0.75, function(a)
						st.bar = 8.4 - 2 * a
					end)
				end },
				{ 1.35, function()
					tum(2.6, 8, { knock = 6, stun = 0.6, fx = item.fx, bag = rec }, "TROPPO ALTO!", 1.2)
				end },
				{ 1.6, function()
					S.anim(0.4, function(a)
						st.bar = 2.6 + 4.4 * S.ease.out(a)
					end)
					if st.P then
						S.warn(st.P, 3.4, 0.75, c)
					end
				end },
				{ 2.35, function()
					tum(3, 3, { knock = 4, fx = item.fx, bag = rec }, "TUM!", 0.8)
					if st.P then
						S.warn(st.P, 3.4, 0.6, c)
					end
				end },
				{ 2.55, function()
					S.anim(0.2, function(a)
						st.bar = 3 + 3 * a
					end)
				end },
				{ 2.8, function()
					tum(3, 3, { knock = 18, up = 14, fx = item.fx, bag = rec }, "MISURATO!", 1.1)
				end },
				{ 3.1, function()
					for _, p in ipairs({ post1, post2, beam, sign, mark, bar, ch1, ch2, stripes[1], stripes[2], stripes[3] }) do
						S.fade(p, 0.4)
					end
				end },
			})
		end,
	}
end
