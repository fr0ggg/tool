-- LIBRERIA (stella J, strike): la libreria che crolla con tutti i libri resta. In piu' proprio alle spalle
-- del nemico sale da terra una libreria piena di libri colorati. Un libro si inclina da solo, "CLIC...":
-- e' il PASSAGGIO SEGRETO! Il cerchio a terra avvisa, poi la libreria gira su se stessa come una porta
-- girevole, "SWOOSH!", e lo spazza via. Mentre gira i libri schizzano fuori dagli scaffali e gli piovono
-- in testa ("STUDIA!"). Alla fine si ferma, un dito di polvere fa "SHHH!" e sprofonda.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(120, 75, 40)
	local BOOKS = { Color3.fromRGB(200, 50, 50), Color3.fromRGB(50, 90, 200), Color3.fromRGB(60, 160, 80), Color3.fromRGB(230, 180, 50) }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WOOD
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 120))
			local L = 3.8
			local fixed = {}
			local function add(p, cf)
				fixed[#fixed + 1] = { p = p, cf = cf }
				return p
			end
			add(S.part({ size = Vector3.new(6, 8, 0.3), color = cW, mat = "Wood", life = L }), CFrame.new(0, 4, 0))
			add(S.part({ size = Vector3.new(0.4, 8, 1.6), color = cW, mat = "Wood", life = L }), CFrame.new(-3, 4, 0))
			add(S.part({ size = Vector3.new(0.4, 8, 1.6), color = cW, mat = "Wood", life = L }), CFrame.new(3, 4, 0))
			for i = 0, 3 do
				add(S.part({ size = Vector3.new(6, 0.3, 1.6), color = cW, mat = "Wood", life = L }), CFrame.new(0, 0.2 + i * 2.6, 0))
			end
			for i = 1, 3 do
				local col = item.colors[i + 1] or BOOKS[i]
				-- libri su tutti e due i lati (e' girevole)
				add(S.part({ size = Vector3.new(5.2, 2, 0.6), color = col, life = L }), CFrame.new(0, 1.4 + (i - 1) * 2.6, -0.45))
				add(S.part({ size = Vector3.new(5.2, 2, 0.6), color = BOOKS[i + 1] or col, life = L }), CFrame.new(0, 1.4 + (i - 1) * 2.6, 0.45))
			end
			local trick = S.part({ size = Vector3.new(0.6, 2.1, 0.8), color = BOOKS[4], life = L })
			local st = { B = nil, d = dir, y = -9, spin = 0, tip = 0 }
			S.loop(function()
				if not trick.Parent then
					return false
				end
				if not st.B then
					return true
				end
				local base = S.face(st.B + UP * st.y, -st.d) * CFrame.Angles(0, st.spin, 0)
				for i = 1, #fixed do
					if fixed[i].p.Parent then
						fixed[i].p.CFrame = base * fixed[i].cf
					end
				end
				trick.CFrame = base * CFrame.new(1.8, 6.2, -0.8) * CFrame.Angles(-st.tip, 0, 0) * CFrame.new(0, 1, 0.1)
				return true
			end, L)
			local B
			S.seq({
				{ 0.15, function()
					local e = S.enemy(u, 55)
					local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.5 then
						d = dir
					end
					st.d = d
					B = S.ground(P + d * 1.5)
					st.B = B
					S.anim(0.4, function(a)
						st.y = -9 * (1 - S.ease.out(a))
					end)
				end },
				{ 0.6, function()
					if not (B and S.alive(rec)) then
						return
					end
					S.anim(0.25, function(a)
						st.tip = 0.6 * a
					end)
					S.say(trick, "CLIC...", c, 0.6)
					S.warn(B, 4, 0.8, c)
				end },
				{ 1.0, function()
					if B then
						S.say(B + UP * 10, "PASSAGGIO SEGRETO!", c, 0.6)
					end
				end },
				{ 1.4, function()
					if not (B and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", B + UP * 9, { tx = "SWOOSH!", c = cW, size = 1.2 })
					S.hit(u, B, 4, 8 * k, { knock = 40, up = 10, fx = item.fx, bag = rec })
					S.anim(1.0, function(a)
						st.spin = math.pi * 3 * S.ease.out(a)
					end)
					S.show("props", B + UP * 5, { mode = "cube", c = BOOKS[1], c2 = BOOKS[2], n = 14, size = 0.9 })
					S.warn(B, 5.5, 0.8, BOOKS[1])
				end },
				{ 2.2, function()
					if not (B and S.alive(rec) and u.alive) then
						return
					end
					S.show("props", B + UP * 9, { mode = "cube", c = BOOKS[3], c2 = BOOKS[4], n = 14, size = 1 })
					S.show("label", B + UP * 7, { tx = "STUDIA!", c = BOOKS[4], size = 1.2 })
					S.hit(u, B, 5.5, 5 * k, { knock = 6, stun = 0.8, fx = item.fx, bag = rec })
				end },
				{ 2.8, function()
					if not B then
						return
					end
					S.say(B + UP * 9, "SHHH!", cW, 0.5)
					S.fx("poof", { c = Color3.fromRGB(200, 190, 170), pos = B + UP * 2, r = 3 })
					S.anim(0.6, function(a)
						st.y = -9 * a * a
					end)
				end },
			})
		end,
	}
end
